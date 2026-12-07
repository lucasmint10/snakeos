# SnakeOS

A minimal 16-bit x86 Real Mode operating system written in NASM assembly that boots directly into a playable **Snake** game using VGA Mode 13h (`320x200`, 256 colors).

## Controls
- **W** — Move Up
- **A** — Move Left
- **S** — Move Down
- **D** — Move Right

*(Hitting the top/bottom walls or your own tail resets the game.)*

## Prerequisites
Make sure you have **NASM**, **QEMU**, and **Make** installed:

- **Ubuntu / Debian / WSL:**
  ```bash
  sudo apt update && sudo apt install nasm qemu-system-x86 make
  ```
- **macOS (Homebrew):**
  ```bash
  brew install nasm qemu make
  ```

## Build & Run
Clone the repository and run `make run` to assemble the disk image and boot it in QEMU:

```bash
git clone https://github.com/lucasmint10/snakeos
cd snakeos
make run
```

To clean build artifacts:
```bash
make clean
```

## Disclaimer

This was made with AI. Specifically Gemini 4 Hydrogen.
