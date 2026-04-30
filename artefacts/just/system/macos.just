# Fix MacBook Pro microphone/audio service
[group('macos')]
[macos]
fix-mic-mbp:
    sudo killall coreaudiod
    sudo launchctl stop com.apple.audio.CoreAudio.agent
    sudo launchctl start com.apple.audio.CoreAudio.agent
