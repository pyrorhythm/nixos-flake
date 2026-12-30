#include "waybar_cffi_module.h"
#include <playerctl/playerctl.h>

const size_t wbcffi_version = 2;

typedef struct {
    GDBusConnection *bus;
    GDBusProxy *mako;
    PlayerctlPlayerManager *players;
    GtkWidget *focus, *reveal, *stack, *playback, *title, *artist;
    GtkWidget *icon, *value, *meter;
    gboolean quiet, has_media;
    guint subscription, timeout, tick, fade;
    gint64 start, changed;
    GtkWidget *next;
    double from, to;
} Island;

static GtkWidget *label(GtkWidget *box, const char *name) {
    GtkWidget *text = gtk_label_new(NULL);
    gtk_widget_set_name(text, name);
    gtk_label_set_single_line_mode(GTK_LABEL(text), TRUE);
    gtk_box_pack_start(GTK_BOX(box), text, FALSE, FALSE, 0);
    return text;
}

static gboolean animations_enabled(Island *i) {
    gboolean enabled;
    g_object_get(gtk_widget_get_settings(i->stack), "gtk-enable-animations", &enabled, NULL);
    return enabled;
}

// Fade the content, not the glass. GtkStack's crossfade superimposes the
// title and meter; its sliding transitions clip the text at the rounded edge.
static gboolean fade_page(GtkWidget *stack, GdkFrameClock *clock, gpointer data) {
    Island *i = data;
    GtkWidget *page = gtk_stack_get_visible_child(GTK_STACK(stack));
    double ms = (gdk_frame_clock_get_frame_time(clock) - i->changed) / 1000.0;
    if (ms < 90) {
        gtk_widget_set_opacity(page, CLAMP(1 - ms / 90, 0, 1));
        return G_SOURCE_CONTINUE;
    }
    if (page != i->next) {
        gtk_widget_set_opacity(page, 1);
        gtk_stack_set_visible_child(GTK_STACK(stack), i->next);
    }
    gtk_widget_set_opacity(i->next, MIN(1, (ms - 90) / 150));
    if (ms < 240) return G_SOURCE_CONTINUE;
    i->fade = 0;
    return G_SOURCE_REMOVE;
}

static void select_page(Island *i, const char *name) {
    GtkWidget *next = gtk_stack_get_child_by_name(GTK_STACK(i->stack), name);
    if (i->next == next) return;
    i->next = next;
    if (gtk_revealer_get_child_revealed(GTK_REVEALER(i->reveal)) && animations_enabled(i)) {
        i->changed = g_get_monotonic_time();
        if (!i->fade) i->fade = gtk_widget_add_tick_callback(i->stack, fade_page, i, NULL);
    } else {
        if (i->fade) gtk_widget_remove_tick_callback(i->stack, i->fade);
        i->fade = 0;
        gtk_widget_set_opacity(next, 1);
        gtk_stack_set_visible_child(GTK_STACK(i->stack), next);
    }
}

static gboolean restore(gpointer data) {
    Island *i = data;
    i->timeout = 0;
    if (i->has_media) select_page(i, "media");
    gtk_revealer_set_reveal_child(GTK_REVEALER(i->reveal), i->has_media);
    return G_SOURCE_REMOVE;
}

// Ease from the currently drawn fraction, including mid-flight key repeats.
static gboolean animate(GtkWidget *bar, GdkFrameClock *clock, gpointer data) {
    Island *i = data;
    double remaining = CLAMP(1.0 - (gdk_frame_clock_get_frame_time(clock) - i->start) / 150000.0, 0, 1);
    double fraction = i->to + (i->from - i->to) * remaining * remaining * remaining;
    gtk_progress_bar_set_fraction(GTK_PROGRESS_BAR(bar), fraction);
    if (remaining > 0) return G_SOURCE_CONTINUE;
    i->tick = 0;
    return G_SOURCE_REMOVE;
}

static void show_hud(Island *i, const char *icon, const char *text, int percent) {
    gtk_label_set_text(GTK_LABEL(i->icon), icon);
    gtk_label_set_text(GTK_LABEL(i->value), text);
    gtk_widget_set_visible(i->meter, percent >= 0);
    gboolean motion = animations_enabled(i);
    if (i->tick && (!motion || percent < 0)) {
        gtk_widget_remove_tick_callback(i->meter, i->tick);
        i->tick = 0;
    }
    if (percent >= 0) {
        i->to = MIN(percent, 100) / 100.0;
        if (motion) {
            i->start = g_get_monotonic_time();
            i->from = gtk_progress_bar_get_fraction(GTK_PROGRESS_BAR(i->meter));
            if (!i->tick) i->tick = gtk_widget_add_tick_callback(i->meter, animate, i, NULL);
        } else {
            gtk_progress_bar_set_fraction(GTK_PROGRESS_BAR(i->meter), i->to);
        }
    }
    select_page(i, "hud");
    gtk_revealer_set_reveal_child(GTK_REVEALER(i->reveal), TRUE);
    if (i->timeout) g_source_remove(i->timeout);
    i->timeout = g_timeout_add(1400, restore, i);
}

static void level(GDBusConnection *bus, const char *sender, const char *path,
                  const char *interface, const char *signal, GVariant *args, gpointer data) {
    const char *kind;
    guint percent;
    gboolean muted;
    if (!g_variant_is_of_type(args, G_VARIANT_TYPE("(sub)"))) return;
    g_variant_get(args, "(&sub)", &kind, &percent, &muted);
    if (percent > 999) return;
    char text[8];
    g_snprintf(text, sizeof text, "%u%%", percent);
    if (g_str_equal(kind, "brightness")) show_hud(data, "", text, percent);
    if (g_str_equal(kind, "volume")) show_hud(data, muted ? "󰝟" : "", muted ? "Mute" : text, percent);
}

static void focus_changed(Island *i, GVariant *changed, const char *const *invalidated) {
    g_autoptr(GVariant) modes = g_dbus_proxy_get_cached_property(i->mako, "Modes");
    gboolean quiet = FALSE;
    if (modes && g_variant_is_of_type(modes, G_VARIANT_TYPE_STRING_ARRAY)) {
        g_autofree const char **names = g_variant_get_strv(modes, NULL);
        quiet = g_strv_contains(names, "do-not-disturb");
    }
    if (i->focus) {
        GtkStyleContext *style = gtk_widget_get_style_context(i->focus);
        if (quiet) gtk_style_context_add_class(style, "active");
        else gtk_style_context_remove_class(style, "active");
        gtk_widget_set_tooltip_text(i->focus, quiet ? "Focus on" : "Focus off");
    } else if (changed && quiet != i->quiet) {
        show_hud(i, "", quiet ? "Focus on" : "Focus off", -1);
    }
    i->quiet = quiet;
}

// Keep the media page current under the HUD. A track change must neither
// dismiss the meter nor restore a stale title when the timer expires.
static void media_changed(Island *i) {
    GList *players = NULL;
    PlayerctlPlayer *active = NULL;
    g_autofree char *instance = NULL;
    PlayerctlPlaybackStatus best = PLAYERCTL_PLAYBACK_STATUS_STOPPED;
    g_object_get(i->players, "players", &players, NULL);
    for (GList *p = players; p; p = p->next) {
        PlayerctlPlaybackStatus status;
        g_autofree char *candidate = NULL;
        g_object_get(p->data, "playback-status", &status, "player-instance", &candidate, NULL);
        // Same order as panel-control, even if players appeared in a different order.
        if (status == PLAYERCTL_PLAYBACK_STATUS_STOPPED || status > best) continue;
        if (status == best && g_strcmp0(candidate, instance) >= 0) continue;
        g_free(instance);
        instance = g_steal_pointer(&candidate);
        active = p->data;
        best = status;
    }
    i->has_media = active != NULL;
    if (active) {
        g_autofree char *title = playerctl_player_get_title(active, NULL);
        g_autofree char *artist = playerctl_player_get_artist(active, NULL);
        g_autofree char *name = NULL;
        g_object_get(active, "player-name", &name, NULL);
        gtk_label_set_text(GTK_LABEL(i->playback), best == PLAYERCTL_PLAYBACK_STATUS_PLAYING ? "" : "");
        gtk_label_set_text(GTK_LABEL(i->title), title && *title ? title : name);
        gtk_label_set_text(GTK_LABEL(i->artist), artist && *artist ? artist : name);
    }
    if (!i->timeout) restore(i);
}

static void add_player(PlayerctlPlayerManager *manager, PlayerctlPlayerName *name, Island *i) {
    PlayerctlPlayer *player = playerctl_player_new_from_name(name, NULL);
    if (!player) return;
    g_signal_connect_swapped(player, "metadata", G_CALLBACK(media_changed), i);
    g_signal_connect_swapped(player, "playback-status", G_CALLBACK(media_changed), i);
    playerctl_player_manager_manage_player(manager, player);
    g_object_unref(player);
    media_changed(i);
}

static void build_island(Island *i, GtkContainer *root) {
    i->reveal = gtk_revealer_new();
    gtk_revealer_set_transition_type(GTK_REVEALER(i->reveal), GTK_REVEALER_TRANSITION_TYPE_SLIDE_RIGHT);
    gtk_revealer_set_transition_duration(GTK_REVEALER(i->reveal), 240);
    gtk_container_add(root, i->reveal);
    i->stack = gtk_stack_new();
    gtk_widget_set_name(i->stack, "island");
    gtk_container_add(GTK_CONTAINER(i->reveal), i->stack);

    GtkWidget *media = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 9);
    i->playback = label(media, "playback");
    GtkWidget *lines = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
    gtk_widget_set_valign(lines, GTK_ALIGN_CENTER);
    gtk_box_pack_start(GTK_BOX(media), lines, TRUE, TRUE, 0);
    i->title = label(lines, "track");
    i->artist = label(lines, "artist");
    for (int n = 0; n < 2; n++) {
        GtkLabel *line = GTK_LABEL(n ? i->artist : i->title);
        gtk_label_set_ellipsize(line, PANGO_ELLIPSIZE_END);
        gtk_label_set_width_chars(line, 22);
        gtk_label_set_max_width_chars(line, 22);
        gtk_label_set_xalign(line, 0);
    }
    gtk_stack_add_named(GTK_STACK(i->stack), media, "media");

    GtkWidget *hud = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 9);
    gtk_widget_set_halign(hud, GTK_ALIGN_CENTER);
    i->icon = label(hud, "level-icon");
    i->meter = gtk_progress_bar_new();
    gtk_widget_set_no_show_all(i->meter, TRUE);
    gtk_widget_set_valign(i->meter, GTK_ALIGN_CENTER);
    gtk_box_pack_start(GTK_BOX(hud), i->meter, FALSE, FALSE, 0);
    i->value = label(hud, "level-value");
    gtk_stack_add_named(GTK_STACK(i->stack), hud, "hud");
    gtk_widget_show_all(i->reveal);

    i->subscription = g_dbus_connection_signal_subscribe(i->bus, NULL, "org.waybar.Island",
        "Level", "/org/waybar/Island", NULL, G_DBUS_SIGNAL_FLAGS_NONE, level, i, NULL);
    i->players = playerctl_player_manager_new(NULL);
    if (!i->players) return;
    g_signal_connect(i->players, "name-appeared", G_CALLBACK(add_player), i);
    g_signal_connect_swapped(i->players, "player-vanished", G_CALLBACK(media_changed), i);
    GList *names = NULL;
    g_object_get(i->players, "player-names", &names, NULL);
    for (GList *p = names; p; p = p->next) add_player(i->players, p->data, i);
}

void *wbcffi_init(const wbcffi_init_info *info, const wbcffi_config_entry *entries, size_t count) {
    GDBusConnection *bus = g_bus_get_sync(G_BUS_TYPE_SESSION, NULL, NULL);
    if (!bus) return NULL;
    Island *i = g_new0(Island, 1);
    i->bus = bus;
    GtkContainer *root = info->get_root_widget(info->obj);
    for (size_t n = 0; n < count; n++) {
        if (g_str_equal(entries[n].key, "focus") && g_str_has_prefix(entries[n].value, "true")) {
            i->focus = gtk_label_new("");
            gtk_widget_set_name(i->focus, "focus");
            gtk_container_add(root, i->focus);
            gtk_widget_show(i->focus);
        }
    }
    if (!i->focus) build_island(i, root);
    i->mako = g_dbus_proxy_new_sync(bus, G_DBUS_PROXY_FLAGS_GET_INVALIDATED_PROPERTIES |
        G_DBUS_PROXY_FLAGS_DO_NOT_AUTO_START, NULL, "org.freedesktop.Notifications",
        "/fr/emersion/Mako", "fr.emersion.Mako", NULL, NULL);
    if (i->mako) {
        focus_changed(i, NULL, NULL);
        g_signal_connect_swapped(i->mako, "g-properties-changed", G_CALLBACK(focus_changed), i);
    }
    return i;
}

void wbcffi_deinit(void *data) {
    Island *i = data;
    if (i->subscription) g_dbus_connection_signal_unsubscribe(i->bus, i->subscription);
    if (i->timeout) g_source_remove(i->timeout);
    if (i->tick) gtk_widget_remove_tick_callback(i->meter, i->tick);
    if (i->fade) gtk_widget_remove_tick_callback(i->stack, i->fade);
    if (i->mako) g_signal_handlers_disconnect_by_data(i->mako, i);
    if (i->players) {
        GList *players = NULL;
        g_object_get(i->players, "players", &players, NULL);
        for (GList *p = players; p; p = p->next) g_signal_handlers_disconnect_by_data(p->data, i);
        g_signal_handlers_disconnect_by_data(i->players, i);
    }
    g_clear_object(&i->mako);
    g_clear_object(&i->players);
    g_object_unref(i->bus);
    g_free(i);
}
