# 📝 Hyprland Sticky Notes Workflow

A lightweight, terminal-centric sticky note system for Hyprland. It utilizes symbolic links to dynamically switch between note contexts without reloading the window manager.

### Key Features

* **Dynamic Context:** Switch active notes via a symlink-based manager.
* **Viewer:** Render Markdown beautifully using **glow**.
* **Editor:** Quick edits using **nano**.
* **UI:** Terminal-based menu selection powered by **gum**.

---

## 1. Prerequisites

Ensure you have the necessary tools installed.

```bash
# Install dependencies (Arch Linux)
yay -S nano glow gum

```

* **nano**: Text editor.
* **glow**: Markdown renderer for the terminal.
* **gum**: Tool for glamorous shell scripts (TUI).

---

## 2. Installation & Setup

### Step 1: Initialize Storage

Create the directory where your markdown files will be stored.

```bash
mkdir -p ~/Notes/

```

### Step 2: Deploy the Manager Script

Place your `notes_manager.sh` script in the configuration directory.

* **Location:** `~/.config/hypr/scripts/notes_manager.sh`
* **Action:** Ensure the script is executable.

```bash
chmod +x ~/.config/hypr/scripts/notes_manager.sh

```

### Step 3: Create System Commands (Wrappers)

Run the following commands to create shortcuts in your shell (`vnote`, `enote`, `snote`). This allows you to invoke notes from any terminal.

```bash
# Ensure local bin exists
mkdir -p ~/.local/bin

# 1. Create Viewer Wrapper (vnote)
echo '#!/bin/bash
kitty --class="glow_widget" --title="Widok Todo" sh -c "glow $HOME/Notes/active.md -p" &' > ~/.local/bin/vnote

# 2. Create Editor Wrapper (enote)
echo '#!/bin/bash
kitty --class="glow_widget" --title="Edycja Todo" sh -c "nano $HOME/Notes/active.md" &' > ~/.local/bin/enote

# 3. Create Manager Symlink (snote)
ln -sf ~/.config/hypr/scripts/notes_manager.sh ~/.local/bin/snote

# 4. Make them executable
chmod +x ~/.local/bin/vnote ~/.local/bin/enote

```

> **Note:** Ensure `~/.local/bin` is in your `$PATH`.

---

## 3. Hyprland Configuration

Add the following bindings to your `userprefs.conf`.

**Important:** The `--class="glow_widget"` flag is required for your window rules (floating, pinning) to apply correctly.

```ini
# --- Sticky Notes Bindings ---

# View Note (Super + N)
bind = $mainMod, N, exec, kitty --class="glow_widget" --title="Widok Todo" sh -c "glow /home/zaruuwa/Notes/active.md -p"

# Edit Note (Super + B)
bind = $mainMod, B, exec, kitty --class="glow_widget" --title="Edycja Todo" sh -c "nano /home/zaruuwa/Notes/active.md"

# Note Manager (Super + Alt + N)
bind = $mainMod ALT, N, exec, kitty --class="glow_widget" --title="Notes Manager" sh -c "snote"

```

---

## 4. Usage

| Command | Keybind | Description |
| --- | --- | --- |
| `snote` | `Super+Alt+N` | Opens the TUI menu to select, add, or delete notes. |
| `vnote` | `Super+N` | Opens the currently active note in **read-only** mode. |
| `enote` | `Super+B` | Opens the currently active note in **edit** mode. |

---