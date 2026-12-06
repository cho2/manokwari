// Taskbar logo selection (Milestone 5).
//
// Order of preference:
//   1. A logo bundled with Manokwari (files/logos/), chosen by the ID= field
//      of /etc/os-release. Deterministic: it does not depend on a branding
//      package being installed, or on where/how a distro names its logo.
//   2. A logo the system provides itself (icon-theme name, or openSUSE's
//      fixed pixmaps path). Covers distros we do not bundle a logo for.
//   3. Manokwari's own generic logo (m.svg).
//   4. The freedesktop "start-here" icon, only if even the bundled files
//      could not be loaded (for example a broken install).
//
// Only ID= is matched, never ID_LIKE=: Ubuntu and Linux Mint say
// ID_LIKE=debian but must not get the Debian logo.

namespace DistroLogo {

    // Value of the ID= line in os-release text, with quotes removed, or null.
    // "ID=" is matched at the start of a line, so ID_LIKE= and VERSION_ID=
    // are not mistaken for it.
    public string? parse_os_id (string contents) {
        foreach (var raw in contents.split ("\n")) {
            var line = raw.strip ();
            if (!line.has_prefix ("ID=")) {
                continue;
            }
            var value = line.substring (3).strip ();
            if (value.length >= 2
                && ((value.has_prefix ("\"") && value.has_suffix ("\""))
                    || (value.has_prefix ("'") && value.has_suffix ("'")))) {
                value = value.substring (1, value.length - 2);
            }
            return value == "" ? null : value;
        }
        return null;
    }

    // File name (inside Config.LOGOS_PATH) of the bundled logo for a
    // distro ID, or null when there is none.
    public string? bundled_file_for_id (string? id) {
        if (id == null) {
            return null;
        }
        switch (id) {
        case "opensuse-tumbleweed":
            return "tumbleweed.svg";
        case "opensuse-leap":
            return "leap.svg";
        case "debian":
            return "debian-swirl.svg";
        case "blankon":
            return "distributor-logo-blankon.svg";
        default:
            return null;
        }
    }

    string? read_os_id () {
        string[] paths = { "/etc/os-release", "/usr/lib/os-release" };
        foreach (var path in paths) {
            try {
                string contents;
                FileUtils.get_contents (path, out contents);
                var id = parse_os_id (contents);
                if (id != null) {
                    return id;
                }
            } catch (FileError e) {
                // Missing or unreadable: try the next location.
            }
        }
        return null;
    }

    Gdk.Pixbuf? load_pixbuf (string path, int size) {
        if (!FileUtils.test (path, FileTest.EXISTS)) {
            return null;
        }
        try {
            // Rasterized at the target size directly: Gtk.Image.set_pixel_size()
            // only affects icon-name images, not file-loaded ones.
            return new Gdk.Pixbuf.from_file_at_size (path, size, size);
        } catch (Error e) {
            stderr.printf ("Unable to load logo %s: %s\n", path, e.message);
            return null;
        }
    }

    public Gtk.Image create_image (int size) {
        var logos_dir = Config.LOGOS_PATH;

        // 1. Bundled logo for this distro.
        var bundled = bundled_file_for_id (read_os_id ());
        if (bundled != null) {
            var pixbuf = load_pixbuf (GLib.Path.build_filename (logos_dir, bundled), size);
            if (pixbuf != null) {
                return new Gtk.Image.from_pixbuf (pixbuf);
            }
        }

        // 2. Logo the system provides.
        if (Gtk.IconTheme.get_default ().has_icon ("distributor-logo")) {
            return new Gtk.Image.from_icon_name ("distributor-logo", Gtk.IconSize.LARGE_TOOLBAR);
        }
        var system_logo = load_pixbuf ("/usr/share/pixmaps/distribution-logos/square-hicolor.svg", size);
        if (system_logo != null) {
            return new Gtk.Image.from_pixbuf (system_logo);
        }

        // 3. Manokwari's own generic logo.
        var generic = load_pixbuf (GLib.Path.build_filename (logos_dir, "m.svg"), size);
        if (generic != null) {
            return new Gtk.Image.from_pixbuf (generic);
        }

        // 4. Last resort.
        return new Gtk.Image.from_icon_name ("start-here", Gtk.IconSize.LARGE_TOOLBAR);
    }
}
