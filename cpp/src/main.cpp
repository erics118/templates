#include <cpp-template/lib.hpp>
#include <cstdio>
#include <cstdlib>
#include <exception>
#include <print>

int main() {
    try {
        std::println("{}", add(2, 3));
    } catch (const std::exception& e) {
        std::fputs(e.what(), stderr);
        std::fputs("\n", stderr);
        return EXIT_FAILURE;
    }
}
