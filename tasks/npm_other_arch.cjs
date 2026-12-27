// Has Node say that it runs on a processor that no package is for, so that a
// command's message about that can be seen.
Object.defineProperty(process, "arch", { value: "riscv64" });
