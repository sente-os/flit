// What std::call_once keeps for each thread, for code compiled by clang. Haiku's
// loader refuses a program with thread-locals of the initial-exec kind, which
// mimalloc and Ladybird ask for, and on arm64 does not know the relocation clang
// reaches others by, so clang's are emulated. Our libstdc++ keeps these two in
// the system's own, so they are kept here instead. clang's configuration gives
// __once_proxy, which reads them, the name it has here.
namespace std {
__thread void* __once_callable;
__thread void (*__once_call)();
}

extern "C" void __once_proxy()
{
    std::__once_call();
}
