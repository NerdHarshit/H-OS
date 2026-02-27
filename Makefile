# Define tools
#CC = i686-linux-gnu-gcc
#LD = i686-linux-gnu-ld
#OBJCOPY = i686-linux-gnu-objcopy

# Folder paths
#BOOT_DIR = boot
#KERNEL_DIR = kernel
#BUILD_DIR = build

#all: $(BUILD_DIR)/os.bin
#	qemu-system-i386 -drive format=raw,file=$(BUILD_DIR)/os.bin

#$(BUILD_DIR)/os.bin: $(BUILD_DIR)/boot.bin $(BUILD_DIR)/kernel.bin
#	# Create empty 1.44MB image
#	dd if=/dev/zero of=$(BUILD_DIR)/os.bin bs=512 count=2880
#	dd if=$(BUILD_DIR)/boot.bin of=$(BUILD_DIR)/os.bin conv=notrunc
#	# Copy kernel starting at sector 2 (seek=1)
#	dd if=$(BUILD_DIR)/kernel.bin of=$(BUILD_DIR)/os.bin seek=1 conv=notrunc
#
#$(BUILD_DIR)/boot.bin: $(BOOT_DIR)/boot.asm
#	mkdir -p $(BUILD_DIR)
#	nasm -f bin $(BOOT_DIR)/boot.asm -o $(BUILD_DIR)/boot.bin

#$(BUILD_DIR)/kernel.bin: $(KERNEL_DIR)/entry.asm $(KERNEL_DIR)/kernel.c linker.ld
#	nasm -f elf32 $(KERNEL_DIR)/entry.asm -o $(BUILD_DIR)/entry.o
#	$(CC) -ffreestanding -m32 -c $(KERNEL_DIR)/kernel.c -o $(BUILD_DIR)/kernel.o
#	$(LD) -m elf_i386 -T linker.ld $(BUILD_DIR)/entry.o $(BUILD_DIR)/kernel.o -o $(BUILD_DIR)/kernel.elf
#	$(OBJCOPY) -O binary $(BUILD_DIR)/kernel.elf $(BUILD_DIR)/kernel.bin

#clean:
#	rm -rf $(BUILD_DIR)

# Simplified Makefile logic
#build/os.bin: build/boot.bin build/kernel.bin
#	# Create a 1.44MB image filled with zeros
#	dd if=/dev/zero of=build/os.bin bs=512 count=2880
#	# Write bootloader to sector 1
#	dd if=build/boot.bin of=build/os.bin conv=notrunc
#	# Write kernel starting at sector 2
#	dd if=build/kernel.bin of=build/os.bin seek=1 conv=notrunc

#all: build/os.bin

#run: all
#	qemu-system-i386 -drive format=raw,file=build/os.bin

all:
	mkdir -p build
	nasm -f bin boot/boot.asm -o build/boot.bin
	nasm -f elf32 kernel/entry.asm -o build/entry.o
	i686-linux-gnu-gcc -ffreestanding -c kernel/kernel.c -o build/kernel.o
	i686-linux-gnu-ld -T linker.ld build/entry.o build/kernel.o -o build/kernel.elf
	i686-linux-gnu-objcopy -O binary build/kernel.elf build/kernel.bin
	truncate -s 512 build/kernel.bin
	dd if=/dev/zero of=build/os.bin bs=512 count=2880
	dd if=build/boot.bin of=build/os.bin conv=notrunc
	dd if=build/kernel.bin of=build/os.bin bs=512 seek=1 conv=notrunc
	qemu-system-i386 -fda build/os.bin