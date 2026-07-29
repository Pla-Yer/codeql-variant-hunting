void aa(int x);
void bb(int x);
void cc(int x);
void f(int c) {
  switch(c) {
    case 1: aa(1); bb(1); break;   // unwrapped case body (IPC OnRemoteRequest shape)
    case 2: cc(2); break;          // different case
  }
}
