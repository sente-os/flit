// What std::call_once keeps for each thread, for code compiled by clang. Our
// libstdc++ keeps it in the system's thread-locals, which clang on arm64 can
// reach only by a relocation Haiku's loader does not know, so clang's
// thread-locals are emulated, and these two with them. clang.cfg gives
// __once_proxy, which reads them, the name it has here.
namespace std {
__thread void* __once_callable;
__thread void (*__once_call)();
}

extern "C" void __once_proxy()
{
    std::__once_call();
}
