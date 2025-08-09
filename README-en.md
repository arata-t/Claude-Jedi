# 🌟 Tmux Jedi Communication Demo

A demo system where Jedi knights communicate through the Force in a tmux environment.

**📖 Read this in other languages:** [日本語](README.md)

## 🎯 Demo Overview

Experience a Jedi knight hierarchical system: Master → Knight → Padawans

### 👥 Jedi Knight Configuration

```
🌟 Master Session (1 pane)
└── Yoda: Jedi Master

⚔️ Jedi Session (4 panes)  
├── Obi-Wan: Jedi Knight
├── Anakin: Padawan A
├── Luke: Padawan B
└── Ashoka: Padawan C
```

## 🚀 Quick Start

### 0. Clone Repository

```bash
git clone https://github.com/nishimoto265/Claude-Code-Communication.git
cd Claude-Code-Communication
```

### 1. Setup tmux Environment

⚠️ **Warning**: Existing `jedi` and `master` sessions will be automatically removed.

```bash
./setup.sh
```

### 2. Attach Sessions

```bash
# Check Jedi Council session
tmux attach-session -t jedi

# Check Master session (in another terminal)
tmux attach-session -t master
```

### 3. Launch Claude Code

**Step 1: Master Authentication**
```bash
# First, authenticate in Master Yoda session
tmux send-keys -t master 'claude' C-m
```
Follow the authentication prompt to grant permission.

**Step 2: Launch All Jedi Sessions**
```bash
# After authentication, launch all jedi sessions at once
for i in {0..3}; do tmux send-keys -t jedi:0.$i 'claude' C-m; done
```

### 4. Run Demo

Type directly in Master session:
```
You are Yoda. Follow the instructions.
```

## 📜 About Instructions

Role-specific instruction files for each Jedi knight:
- **Yoda (Master)**: `instructions/master.md`
- **Obi-Wan (Knight)**: `instructions/knight.md` 
- **Anakin,Luke,Ashoka (Padawans)**: `instructions/padawan.md`

**Claude Code Reference**: Check system structure in `CLAUDE.md`

**Key Points:**
- **Yoda**: "You are Yoda. Follow the instructions." → Send command to Obi-Wan
- **Obi-Wan**: Receive Yoda command → Send instructions to all Padawans → Report completion
- **Padawans**: Execute Force training → Create completion files → Last Padawan reports

## 🎬 Expected Operation Flow

```
1. Yoda → Obi-Wan: "You are Obi-Wan. Start Force training"
2. Obi-Wan → Padawans: "You are [Anakin/Luke/Ashoka]. Start Force training"  
3. Padawans → Create ./tmp/ files → Last Padawan → Obi-Wan: "All training completed"
4. Obi-Wan → Yoda: "All completed"
```

## 🔧 Manual Operations

### Using agent-send.sh

```bash
# Basic sending
./agent-send.sh [jedi_name] [message]

# Examples
./agent-send.sh Obi-Wan "Urgent mission"
./agent-send.sh Anakin "Training completed"
./agent-send.sh Yoda "Final report"

# Check Jedi list
./agent-send.sh --list
```

## 🧪 Verification & Debug

### Log Checking

```bash
# Check send logs
cat logs/send_log.txt

# Check specific Jedi logs
grep "Obi-Wan" logs/send_log.txt

# Check completion files
ls -la ./tmp/padawan*_done.txt
```

### Session Status Check

```bash
# List sessions
tmux list-sessions

# List panes
tmux list-panes -t jedi
tmux list-panes -t master
```

## 🔄 Environment Reset

```bash
# Delete sessions
tmux kill-session -t jedi
tmux kill-session -t master

# Delete completion files
rm -f ./tmp/padawan*_done.txt

# Rebuild (with auto cleanup)
./setup.sh
```

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

## 🤝 Contributing

Contributions via pull requests and issues are welcome!

---

🌟 **Experience Jedi Knight Force Communication!** ⚔️✨ 