set pagination off
set confirm off
set print pretty off
run fetch --dump html --terminate-ms 6000 "http://127.0.0.1:8099/matrix.html?frames=2147483648&ch=2147483648&copy=1&dst=4&plane=2147483647&count=1"
printf "\n=== SIGSEGV ===\n"
bt 4
printf "\n=== frame 1: AudioData.copyTo ===\n"
frame 1
info args
p/x self._data.ptr
p/x self._data.len
p/x byte_length
printf "\n=== faulting instruction / registers ===\n"
x/3i $pc
p/x $rsi
p/x $rdx
p $_siginfo._sifields._sigfault.si_addr
printf "\n=== expected: rsi == si_addr == UINTPTR_MAX + (2^31-1)*2^31*4 ===\n"
p/x (unsigned long)(0xffffffffffffffffULL + (unsigned long long)((2147483647ULL*2147483648ULL*4ULL)))
quit
