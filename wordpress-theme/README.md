# WordPress version — OCC Portfolio theme

This is the **WordPress** version of the three-member portfolio: one custom theme that gives you
one website with four pages.

| Page | Address | Design |
|---|---|---|
| Home (group) | `/` | Navy + cream, photo-first |
| Gerome Miñoza | `/gerome/` | Army field-manual theme |
| Leah Mae Actub | `/leah/` | Cinematic poster / film-roll theme |
| Marvin John Saa | `/marvin/` | Developer terminal at sunset |

Requires WordPress 6.0+ and PHP 7.4+. No plugins needed.

The theme folder is `occ-portfolio/`. A ready-to-upload copy is `occ-portfolio.zip`.

---

## 1. Install (3 minutes)

**Easiest way to try it on your computer:** install [LocalWP](https://localwp.com) (free), create a site, then follow the steps below.

1. In WordPress admin go to **Appearance → Themes → Add New Theme → Upload Theme**.
2. Choose `occ-portfolio.zip` → **Install Now** → **Activate**.

When you activate the theme it automatically:
- creates four pages: **Home, Gerome, Leah, Marvin**;
- makes **Home** the front page;
- turns on pretty links (`/gerome/`, `/leah/`, `/marvin/`).

Open your site — all four pages work and share the same navigation.

> The page content box in WordPress stays empty on purpose. The words and photos come from the theme's data files (below), so the design never breaks.

---

## 2. Where everything lives

```
occ-portfolio/
  inc/data/            ← ALL the words. Edit these.
     group.php           homepage text + homepage gallery
     gerome.php          Gerome's page
     leah.php            Leah's page
     marvin.php          Marvin's page
  assets/images/       ← ALL the photos
     group/  gerome/  leah/  marvin/
  assets/css/          ← the designs (one file per page)
  front-page.php, page-gerome.php, page-leah.php, page-marvin.php   ← page layouts
```

**Words → `inc/data/*.php`. Photos → `assets/images/<name>/`.**

### Edit text inside WordPress
**Appearance → Theme File Editor** → choose *OCC Portfolio* → open `inc/data/gerome.php` (or another) → change the text between the quotes → **Update File**.

### Edit on your computer
Edit the files, then zip the `occ-portfolio` folder again and upload it (Appearance → Themes → Upload; WordPress will offer to replace the old version).

### Rules for the data files
- Change only the text between the `"quotes"`. Keep the quotes, commas `,` and brackets `[ ]`.
- To hide something, make it empty: `""`. To remove a project/hobby/etc., delete its whole `[ ... ],` block.
- To add one, copy a block, paste it below, and change the words.
- Don't type a straight double quote `"` inside text — use curly quotes “ ”.
- If the site shows a white screen after an edit, you deleted a quote, comma or bracket. The Theme File Editor shows the problem line and restores the previous version if you don't save.

---

## 3. Change a photo or add gallery photos

1. Put the new `.jpg` in that person's folder: `assets/images/leah/new-photo.jpg`.
   - *With a host's File Manager/FTP:* `wp-content/themes/occ-portfolio/assets/images/leah/`.
   - *Or* add it to the folder on your computer and re-zip the theme.
2. In `inc/data/leah.php`:
   - profile picture → `'profile' => "new-photo.jpg",`
   - gallery → add a block: `[ 'file' => "new-photo.jpg", 'caption' => "What it shows" ],`
3. If a face is cut off, change `'profilePosition' => "50% 25%"` (left/right %, up/down %).

Photo tips: `.jpg`, about 1000–1600 px wide, under ~400 KB each.

The homepage gallery is in `inc/data/group.php` (`owner` is `gerome`, `leah`, `marvin` or `group`). The group photo is `assets/images/group/trio.jpg`.

---

## 4. Other things you can edit (in each person's data file)

| What | Key |
|---|---|
| Names, nickname, role, tagline | `name`, `role`, `tagline`, `statement` |
| About me | `about` |
| Personal background | `facts` |
| Hobbies | `hobbies` |
| Skills | `skills` |
| Education | `education` |
| Projects | `projects` |
| Achievements / certificates | `achievements` |
| Section headings | `titles` |
| Email and social links | `contact` |

---

## 5. Putting the WordPress site online

WordPress needs PHP and a MySQL database, so it can't be hosted on a plain static host. Options:

- **Free shared hosting** with WordPress support (for example InfinityFree) — create a site, install WordPress, then upload the theme zip as in step 1.
- **Any paid WordPress host** — same steps.
- **Render:** Render's *Static Site* can't run WordPress, but a **Docker Web Service** can — see "Deploy WordPress on Render" below.

Ask your teacher where the site should be hosted — often a LocalWP demo or a free host is enough.

---

## Deploy WordPress on Render (Docker Web Service)

Files used: `Dockerfile` and `render-entrypoint.sh` (in this folder). Render has no MySQL, so you also need **one MySQL database** from somewhere else (step 1).

> This setup is written to follow Render's and WordPress's documented behaviour, but it has not been run on Render yet. If a step fails, read the service **Logs** (lines starting with `[render]` come from our script) and send the error.

### 1. Get a MySQL database (free option)
Create a small MySQL database at any provider that offers a free MySQL plan (for example Aiven or Clever Cloud — check that the free plan still exists). Write down:
`host`, `port`, `database name`, `user`, `password`, and whether it **requires SSL**.
(Paid, all-Render alternative: a Render *Private Service* running MariaDB with a disk.)

### 2. Push this repo to GitHub
The `wordpress-theme` folder must be in the repo (it already is if you pushed the whole project).

### 3. Create the Render service
1. Render dashboard → **New + → Web Service** → connect the repo.
2. **Root Directory:** `wordpress-theme`
3. **Runtime / Language:** `Docker` (Render finds the `Dockerfile` automatically).
4. **Instance type:** Free (or any).
5. **Environment variables** (Advanced → Add environment variable):

| Key | Value |
|---|---|
| `DB_HOST` | `host:port` of your MySQL, e.g. `mysql-xxxx.example.com:3306` |
| `DB_NAME` | database name |
| `DB_USER` | database user |
| `DB_PASSWORD` | database password |
| `DB_SSL` | `true` if the provider requires SSL, otherwise `false` |
| `WP_ADMIN_USER` | the admin username you want (not `admin`) |
| `WP_ADMIN_PASSWORD` | a strong password (keep it secret) |
| `WP_ADMIN_EMAIL` | your real email |
| `SITE_TITLE` | optional, e.g. `OCC BSIT Portfolio` |

6. **Create Web Service**. The first build takes a few minutes.

### 4. What happens on start
`render-entrypoint.sh` connects to your database, installs WordPress **only if it is not installed yet**, activates the theme (which creates Home, Gerome, Leah, Marvin and the `/gerome/` style links) and starts Apache. Open `https://<your-service>.onrender.com/` and `/wp-admin`.

### 5. Things to know
- **Free instances sleep** after ~15 minutes without visitors; the first visit afterwards can take 1–2 minutes. Open the site before showing it to your teacher.
- Your text and photos live **inside the theme in the image**, so every redeploy brings them back. To change them, edit `inc/data/*.php` or the photos in `assets/images/`, then `git push` (Render rebuilds).
- Anything created only in wp-admin (new media uploads, new plugins) is **not** kept between redeploys, because Render's free disk is temporary. Pages, settings and users **are** kept — they are in your MySQL database.
- Core auto-updates are switched off on purpose.
- `WP_ADMIN_PASSWORD` is only used the first time. To change it later, use **Users → Profile** in wp-admin.

## Troubleshooting

- **`/gerome/` shows "Page not found"** — go to **Settings → Permalinks** and click **Save Changes**, and check that pages with the slugs `gerome`, `leah`, `marvin` exist (Pages → All Pages).
- **Homepage shows my blog** — **Settings → Reading** → "Your homepage displays" → *A static page* → Homepage: **Home**.
- **A page looks unstyled** — make sure the theme is *OCC Portfolio* (Appearance → Themes), then hard-refresh (Ctrl + Shift + R).
- **Fonts look different offline** — fonts load from Google Fonts and need an internet connection.
- **If you rename a page** — the layout is chosen by the page slug, or choose it under *Page Attributes → Template* (Gerome / Leah / Marvin Portfolio).
