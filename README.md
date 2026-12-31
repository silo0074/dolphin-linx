<p align="center">
  <img src="logo.png" alt="LinX Logo" width="120" />
</p>

# LinX (Linux Xplorer)

**LinX** is a customized build of **KDE Dolphin** and its supporting KIO / Baloo modules with enhanced search capabilities and workflow improvements, compiled into a single isolated prefix so it can run alongside your system's default Dolphin installation.

---

## Repositories

LinX orchestrates builds across the following custom forks into the `main` branch that tracks upstream KDE changes:

| Repository | Description |
| :--- | :--- |
| [**dolphin-linx**](https://github.com/silo0074/dolphin-linx) | Main orchestrator repository (`build.sh`, `run_dolphin.sh`, documentation) |
| [**linx-kio**](https://github.com/silo0074/linx-kio) | Modified KDE KIO framework (`filenamesearch` worker & search behavior) |
| [**linx-baloo-widgets**](https://github.com/silo0074/linx-baloo-widgets) | Modified Baloo Widgets integration |
| [**linx-kio-extras**](https://github.com/silo0074/linx-kio-extras) | Modified KIO Extras workers and protocol handlers |
| [**linx-ffmpegthumbs**](https://github.com/silo0074/linx-ffmpegthumbs) | Modified video preview sequence |
| [**linx-dolphin-app**](https://github.com/silo0074/linx-dolphin-app) | Modified KDE Dolphin application & search UI |

---

## What's New Over Upstream Dolphin

### Improved Search Options & Deep Search
LinX expands Dolphin's search options to give fine-grained control over normal (non-indexed) searches without needing an external search tool for everyday queries:

**Search Settings:**
* **Match whole word**
* **Match case**
* **Regular expression**
* **Search hidden** files and folders
* **Boolean Mode:** Combine terms using **AND** or **OR** logic
* **Word and folder exclusion:** Exclude items from results using prefix modifiers:
    * `-` excludes a word (e.g. `report -draft`).
    * `-/` excludes a folder (e.g. `cat -/excluded_folder`).

    To search for a literal hyphen (-), surround it in double quotes (e.g. `"-draft"`). 
    If a folder name contains spaces, replace the spaces with underscores (_).

**Deep Search:** Search inside **Archives**, **Documents**, and **Multimedia** files.

![LinX Search Filter Options](screenshots/Search_filter.png)

### Bookmark Organizer
Dolphin now has an `Organize Bookmarks` feature that can be accessed from Bookmarks menu. Bookmarks can be manually sorted by drag-and-drop or automatically by name, deleted or edited. There is also an Import/Export option used to backup the xml bookmark file. Folders can now be deleted, whereas in upstream Dolphin version they cannot.

### Other changes

**Dolphin**
* When a pasted URL points to a file, opens the folder and selects the file instead of opening the file.
* Added an option in Settings to toggle video sequence preview on/off.
* Display audio/video duration (if column is enabled) even when a folder is not indexed by Baloo.
* Make previews independent per view mode. For example previews can be on for Icons view but off for Details view.
* Extend automatic search timeout from 500ms to 2000ms.

**ffmpegthumbs**
* **Thumbnails**: Draws a progress line at the bottom of the sequence thumbnail to indicate the position in the video timeline.

**Baloo Widgets**
* **Tags**: Emit tagsModified signal after re-indexing so Dolphin can refresh tags:/ view when a tag is changed.

**KIO**
* **Thumbnails**: Selects proper thumbnailer to enable video preview sequence.
* **Search and dir lister**: Fix unwanted search triggering when a search results tab is open and a file is changed anywhere on the system.
* **Trash**: Cache mount table and emptiness states to disk to avoid probing sleeping disks. When external disks are mounted, deleting a file will wake up ALL drives unrelated to file being deleted. This adds seconds of lag and also leads to unnecessary power consumption and wear of HDDs. Caching the mounted drives solves the issue while still preserving the mounting/unmounting detection.

**KIO-Extras**
* **Search**: Implements advanced search options to match new Dolphin UI options. Makes use of rg (ripgrep) and rga (ripgrep-all).

## Building and Installing

### Prerequisites
Make sure you have a C++ compiler, `git`, `cmake`, `ninja`, `extra-cmake-modules`, and the Qt6 / KDE Frameworks 6 development packages installed on your distribution (matching your installed KF6/Qt6 version).

#### Arch
```bash
sudo pacman -S --needed extra-cmake-modules base-devel cmake ninja qt6-base qt6-declarative kio kcmutils knewstuff kcoreaddons ki18n kdbusaddons kbookmarks kconfig kparts solid kiconthemes kcompletion ktextwidgets knotifications kcrash kwindowsystem kwidgetsaddons kcodecs kguiaddons kcolorscheme kfilemetadata baloo baloo-widgets kuserfeedback packagekit-qt6
```

#### Fedora
```bash
sudo dnf install @development-tools git cmake ninja-build extra-cmake-modules \
  qt6-qtbase-devel qt6-qtdeclarative-devel \
  kf6-kio-devel kf6-kcmutils-devel kf6-knewstuff-devel kf6-kcoreaddons-devel \
  kf6-ki18n-devel kf6-kdbusaddons-devel kf6-kbookmarks-devel kf6-kconfig-devel \
  kf6-kparts-devel kf6-solid-devel kf6-kiconthemes-devel kf6-kcompletion-devel \
  kf6-ktextwidgets-devel kf6-knotifications-devel kf6-kcrash-devel \
  kf6-kwindowsystem-devel kf6-kwidgetsaddons-devel kf6-kcodecs-devel \
  kf6-kguiaddons-devel kf6-kcolorscheme-devel kf6-kfilemetadata-devel \
  kf6-baloo-devel baloo-widgets-devel kuserfeedback-devel packagekit-qt6-devel
```

#### openSUSE
```bash
sudo zypper install -t pattern devel_basis
sudo zypper install git cmake ninja extra-cmake-modules \
  qt6-base-devel qt6-declarative-devel \
  kf6-kio-devel kf6-kcmutils-devel kf6-knewstuff-devel kf6-kcoreaddons-devel \
  kf6-ki18n-devel kf6-kdbusaddons-devel kf6-kbookmarks-devel kf6-kconfig-devel \
  kf6-kparts-devel kf6-solid-devel kf6-kiconthemes-devel kf6-kcompletion-devel \
  kf6-ktextwidgets-devel kf6-knotifications-devel kf6-kcrash-devel \
  kf6-kwindowsystem-devel kf6-kwidgetsaddons-devel kf6-kcodecs-devel \
  kf6-kguiaddons-devel kf6-kcolorscheme-devel kf6-kfilemetadata-devel \
  kf6-baloo-devel kf6-baloo-widgets-devel kuserfeedback-devel packagekit-qt6-devel
```

#### Debian / Ubuntu
```bash
sudo apt update
sudo apt install build-essential git cmake ninja-build extra-cmake-modules qt6-base-dev qt6-declarative-dev
sudo apt build-dep dolphin kio kio-extras baloo-widgets ffmpegthumbs
```

### Clone and Build
Create a workspace folder, clone `dolphin-linx`, and run `src/build.sh` from the workspace root. The script automatically clones all module repositories in dependency order and installs everything into `$HOME/.local/linx` by default:

```bash
mkdir -p ~/KDE_Dolphin_LinX && cd ~/KDE_Dolphin_LinX
git clone https://github.com/silo0074/dolphin-linx.git
chmod +x dolphin-linx/src/build.sh dolphin-linx/src/run_dolphin.sh
./dolphin-linx/src/build.sh
```

> **Note**: this could take a long time to compile.

This creates the following workspace layout and installs binaries, libraries, plugins, and shared data into one prefix:

```plain
KDE_Dolphin_LinX/
├── dolphin-linx/
├── linx-kio/
├── linx-baloo-widgets/
├── linx-kio-extras/
└── linx-ffmpegthumbs/
└── linx-dolphin-app/
```

To install into a custom directory instead of `$HOME/.local/linx`, set `LINX_PREFIX`:

```bash
LINX_PREFIX=/opt/linx ./dolphin-linx/src/build.sh
```

## Running LinX

The build script will create a desktop icon and one under system menu. The `run_dolphin.sh` can also be used. Both options set environment variables so Dolphin LinX loads the custom libraries, plugins, and data files from your LinX prefix rather than your system packages:

```bash
./dolphin-linx/src/run_dolphin.sh
```

If you installed to a custom `LINX_PREFIX`, pass the same variable when launching:

```bash
LINX_PREFIX=/opt/linx ./dolphin-linx/src/run_dolphin.sh
```

## Uninstall

Script uninstall.sh removes:
- The installed prefix ($LINX_PREFIX, defaulting to `$HOME/.local/linx`)
- The icon copies in both $PREFIX/share and ~/.local/share
- The desktop entry in `~/.local/share/applications/` and desktop shortcut in `~/Desktop/` (or xdg-user-dir DESKTOP)
- Optionally (only if you pass `--purge-src`) the cloned module repositories/build folders if run from the workspace.

```bash
./dolphin-linx/src/uninstall.sh
```

## Enable Debug Logging

To inspect KIO, dirlister, and Dolphin debug logs in the terminal:

```bash
LINX_DEBUG=1 ./dolphin-linx/src/run_dolphin.sh
```

## Commit history
> **Tip**: If you wish to see all my commits in a repository, cd to that folder and run:
 ```bash
 git log --author="Liviu Istrate" --format="%h %ad %s" --date=short
```

To display commit title and body:
```bash
git log --author="Liviu Istrate" --format="---%n%h %ad %s%n%n%b" --date=short
```