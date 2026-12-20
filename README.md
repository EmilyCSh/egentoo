# egentoo (Emily's Gentoo)

Beautiful, Modern & Opinionated Gentoo by Emily. Just kidding, I'm not a capitalist technobro.
But yes, this is my Gentoo overlay!

## Setup

### Using `eselect repository`

```sh
eselect repository add egentoo git https://github.com/EmilyCSh/egentoo.git
emaint sync -r egentoo
```

### Or manually via `/etc/portage/repos.conf/egentoo.conf`

```ini
[egentoo]
location = /var/db/repos/egentoo
sync-type = git
sync-uri = https://github.com/EmilyCSh/egentoo.git
auto-sync = yes
```

### Selecting the `egentoo` profile

```sh
eselect profile list
eselect profile set egentoo:amd64/egentoo
```

## Migrating from `default/linux/amd64/23.0/musl/llvm/systemd`

The `egentoo:amd64/egentoo` profile replaces upstream `sys-libs/musl::gentoo` with **`sys-libs/dmusl`**.

1. **Switch from `sys-libs/musl::gentoo` to `sys-libs/dmusl`**:
   ```sh
   FEATURES="-collision-protect -protect-owned" emerge -1av --nodeps sys-libs/dmusl
   emerge -1av sys-libs/musl::egentoo virtual/libcrypt::egentoo
   ```
2. **Rebuild preserved libs and update `@world`:**
   ```sh
   emerge -av @preserved-rebuild
   emerge -auDNv @world
   emerge --depclean -a
   ```

### Checking for newer upstream `::gentoo` packages (development only)

[scripts/check-gentoo-updates.py](./scripts/check-gentoo-updates.py) checks whether `::gentoo` has any visible package versions newer than `::egentoo` and exits with a non-zero status if so.

To run it automatically on every `sudo emaint --auto sync` and make the sync fail when `::egentoo` is behind, install it as a Portage `postsync.d` hook from the repository root:

```sh
sudo install -d -m 755 /etc/portage/postsync.d
sudo cp scripts/check-gentoo-updates.py /etc/portage/postsync.d/90-egentoo-check-updates
```

You can also run it manually at any time:

```sh
./scripts/check-gentoo-updates.py
```

