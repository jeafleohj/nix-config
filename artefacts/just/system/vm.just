[group('vm')]
[linux]
windows:
    qemu-system-x86_64 \
      -enable-kvm \
      -cpu host \
      -smp 4 \
      -m 6G \
      -drive file=/home/leohj/vms/mu-windows.qcow2,if=virtio,format=qcow2 \
      -cdrom /home/leohj/isos/Win10_22H2_English_x64v1.iso \
      -drive file=/home/leohj/isos/virtio-win-0.1.271.iso,media=cdrom,if=ide,index=1 \
      -boot order=d \
      -netdev user,id=net0 \
      -device virtio-net-pci,netdev=net0 \
      -vga std \
      -device usb-ehci,id=ehci \
      -device usb-tablet,bus=ehci.0 \
      -display gtk,show-cursor=on

[group('vm')]
[linux]
windows-run:
    qemu-system-x86_64 \
      -enable-kvm \
      -cpu host \
      -smp 4 \
      -m 4G \
      -drive file=/home/leohj/vms/mu-windows.qcow2,if=virtio,format=qcow2 \
      -drive file=/home/leohj/isos/virtio-win-0.1.271.iso,media=cdrom,if=ide,index=1 \
      -boot order=d \
      -netdev user,id=net0 \
      -device virtio-net-pci,netdev=net0 \
      -device qxl-vga,vgamem_mb=32,ram_size_mb=64,vram_size_mb=64 \
      -device usb-ehci,id=ehci \
      -device virtio-serial \
      -chardev spicevmc,id=vdagent,debug=0,name=vdagent \
      -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 \
      -device usb-tablet,bus=ehci.0 \
      -display spice-app,show-cursor=on
