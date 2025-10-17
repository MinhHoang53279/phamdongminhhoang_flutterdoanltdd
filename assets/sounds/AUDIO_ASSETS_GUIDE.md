# 🎵 Audio Assets Guide

## 📁 Directory Structure

```
assets/sounds/
├── music/              # Background music tracks
│   ├── menu_music.mp3
│   ├── battleship_music.mp3
│   ├── sudoku_music.mp3
│   ├── game_2048_music.mp3
│   └── rubik_music.mp3
│
└── sfx/               # Sound effects
    ├── button_tap.mp3
    ├── game_start.mp3
    ├── game_win.mp3
    ├── game_lose.mp3
    ├── achievement.mp3
    ├── ship_place.mp3
    ├── water_hit.mp3
    ├── ship_hit.mp3
    ├── ship_sunk.mp3
    ├── explosion.mp3
    ├── power_up.mp3
    ├── countdown.mp3
    └── error.mp3
```

## 🎼 Music Files (5 tracks)

### 1. **menu_music.mp3** (Menu/Home screen)
- **Duration:** 2-3 minutes (loopable)
- **Style:** Upbeat, modern, electronic
- **Mood:** Welcoming, exciting, engaging
- **Suggested BPM:** 120-140
- **Keywords:** cyber, digital, gaming, futuristic

### 2. **battleship_music.mp3** (Battleship game)
- **Duration:** 2-4 minutes (loopable)
- **Style:** Tense, strategic, naval theme
- **Mood:** Suspenseful, focused, tactical
- **Suggested BPM:** 80-110
- **Keywords:** naval, military, strategic, ocean

### 3. **sudoku_music.mp3** (Sudoku game)
- **Duration:** 2-3 minutes (loopable)
- **Style:** Calm, focused, minimalistic
- **Mood:** Relaxing, concentrated, zen
- **Suggested BPM:** 60-90
- **Keywords:** puzzle, zen, calm, meditative

### 4. **game_2048_music.mp3** (2048 game)
- **Duration:** 2-3 minutes (loopable)
- **Style:** Upbeat, rhythmic, addictive
- **Mood:** Fast-paced, fun, energetic
- **Suggested BPM:** 130-150
- **Keywords:** puzzle, fast, dynamic, fun

### 5. **rubik_music.mp3** (Rubik's Cube game)
- **Duration:** 2-3 minutes (loopable)
- **Style:** Electronic, rhythmic, puzzle-like
- **Mood:** Challenging, engaging, energetic
- **Suggested BPM:** 120-140
- **Keywords:** puzzle, 3D, challenging, modern

---

## 🔊 Sound Effects (13 SFX)

### UI Interactions
- **button_tap.mp3** - Click sound for buttons (50-100ms)
- **error.mp3** - Error notification sound (200-300ms)

### Game Events
- **game_start.mp3** - Game start fanfare (1-2s)
- **game_win.mp3** - Victory jingle (2-3s)
- **game_lose.mp3** - Defeat sound (1-2s)
- **achievement.mp3** - Achievement unlock (1-2s)

### Battleship Specific
- **ship_place.mp3** - Ship placement sound (100-200ms)
- **water_hit.mp3** - Miss/water splash (300-500ms)
- **ship_hit.mp3** - Hit sound (300-500ms)
- **ship_sunk.mp3** - Ship destruction (1-2s)
- **explosion.mp3** - Special attack explosion (500ms-1s)

### Power-ups & Special
- **power_up.mp3** - Power-up activation (300-500ms)
- **countdown.mp3** - Timer countdown tick (100-200ms)

---

## 📋 Audio Specifications

### Music Files
- **Format:** MP3 (recommended) or OGG
- **Bitrate:** 128-192 kbps (balance quality/size)
- **Sample Rate:** 44.1 kHz
- **Channels:** Stereo
- **Loop:** Should loop seamlessly (fade in/out at ends)
- **Max File Size:** 3-5 MB per track

### Sound Effects
- **Format:** MP3 or WAV
- **Bitrate:** 96-128 kbps (SFX don't need high bitrate)
- **Sample Rate:** 22.05 kHz or 44.1 kHz
- **Channels:** Mono (for UI) or Stereo (for game events)
- **Max File Size:** 50-200 KB per SFX

---

## 🎨 Where to Find Royalty-Free Audio

### Music Sources
1. **Uppbeat** - https://uppbeat.io/ (Free for YouTube, paid for apps)
2. **Epidemic Sound** - https://www.epidemicsound.com/ (Paid subscription)
3. **AudioJungle** - https://audiojungle.net/ (Pay per track)
4. **Free Music Archive** - https://freemusicarchive.org/ (Free, CC licenses)
5. **Incompetech** - https://incompetech.com/ (Free with attribution)
6. **Bensound** - https://www.bensound.com/ (Free with attribution)

### SFX Sources
1. **Freesound** - https://freesound.org/ (Free, CC licenses)
2. **Zapsplat** - https://www.zapsplat.com/ (Free with attribution)
3. **Soundbible** - https://soundbible.com/ (Free, public domain)
4. **99Sounds** - https://99sounds.org/ (Free sample packs)
5. **BBC Sound Effects** - https://sound-effects.bbcrewind.co.uk/ (Free, research use)
6. **Soundsnap** - https://www.soundsnap.com/ (Paid subscription)

---

## 🛠️ Audio Editing Tools

### Free Tools
- **Audacity** - https://www.audacityteam.org/ (Best free audio editor)
- **Ocenaudio** - https://www.ocenaudio.com/ (Simple & fast)
- **WavePad** - https://www.nch.com.au/wavepad/ (Easy to use)

### Paid Tools
- **Adobe Audition** - Professional audio editor
- **FL Studio** - Music production
- **Ableton Live** - Music production & live performance

---

## ⚙️ How to Process Audio Files

### 1. Normalize Volume
```
- Open in Audacity
- Select All (Ctrl+A)
- Effect → Normalize → Set to -3dB
- Export
```

### 2. Create Seamless Loop
```
- Open in Audacity
- Trim silence at start/end
- Effect → Fade In (first 1s)
- Effect → Fade Out (last 1s)
- Test loop by duplicating track
- Export
```

### 3. Convert to MP3
```
- Open in Audacity
- File → Export → Export as MP3
- Quality: 128-192 kbps
- Save with correct filename
```

### 4. Reduce File Size
```
- Use lower bitrate (96-128 kbps for SFX)
- Use mono instead of stereo for UI sounds
- Trim unnecessary silence
- Use OGG format (better compression than MP3)
```

---

## 🚀 Quick Start Guide

### Option 1: Use Placeholder Sounds (Testing)
For now, the app will handle missing audio files gracefully with error messages. You can test all features without actual audio files.

### Option 2: Add Real Audio Files
1. Download audio files from sources above
2. Rename files to match the names in this guide
3. Process files using instructions above
4. Place files in correct directories (`music/` or `sfx/`)
5. Test in app with Settings → Audio → Test buttons

### Option 3: Commission Custom Audio
- **Fiverr** - https://www.fiverr.com/ ($20-100 per track)
- **Upwork** - https://www.upwork.com/ (hire audio designer)
- **SoundBetter** - https://soundbetter.com/ (professional audio services)

---

## 📱 How the App Uses Audio

### Music Playback
```dart
// Play music track
AudioService().playMusic(MusicTrack.menu);

// Stop music
AudioService().stopMusic();

// Pause music
AudioService().pauseMusic();

// Resume music
AudioService().resumeMusic();
```

### Sound Effects
```dart
// Play SFX
AudioService().playSFX(SoundEffect.buttonTap);
AudioService().playSFX(SoundEffect.gameWin);
AudioService().playSFX(SoundEffect.shipHit);
```

### Volume Control
- Master Volume: Controls overall volume (0.0 - 1.0)
- Music Volume: Controls music track volume (0.0 - 1.0)
- SFX Volume: Controls sound effects volume (0.0 - 1.0)

Final Volume = Master × (Music or SFX)

---

## 🎯 Testing Checklist

- [ ] All music files play without errors
- [ ] Music loops seamlessly (no gaps/pops)
- [ ] All SFX files play without errors
- [ ] Volume controls work properly
- [ ] Music fades in/out smoothly
- [ ] No audio clipping or distortion
- [ ] File sizes are optimized
- [ ] App handles missing audio gracefully

---

## 📄 Licensing Reminder

⚠️ **IMPORTANT:** Make sure you have proper licenses for all audio files you use in production. 

- Personal projects: Often free with attribution
- Commercial apps: Requires paid licenses or royalty-free tracks
- Always read the license terms carefully
- Keep license documentation for all audio assets

---

## 💡 Tips & Best Practices

1. **Test on Real Device:** Audio sounds different on phone speakers vs headphones
2. **Balance Volumes:** SFX shouldn't overpower music
3. **Keep Files Small:** Mobile apps need to be lightweight
4. **Provide Mute Option:** Always let users disable audio
5. **Use Haptic Feedback:** Complement audio with vibration
6. **Consider Accessibility:** Don't rely solely on audio for important info
7. **Test Battery Impact:** Audio playback affects battery life
8. **Cache Audio:** Preload frequently used sounds

---

**Questions?** Contact the audio designer or check the Flutter documentation for `audioplayers` package.

**Last Updated:** October 12, 2025







