void kernel_main() {
    // Use volatile to prevent the compiler from optimizing this away
    volatile char* video = (volatile char*) 0xB8000;
    video[0] = 'O';
    video[1] = 0x0F; // Bright white text
    
    while(1); // Ensure the kernel never returns
}