char* readRaw();
char* other();
void pos() { char* p = readRaw(); int v = *reinterpret_cast<int*>(p); }   // positive: cast operand = readRaw return
void neg() { char* q = other();   int v = *reinterpret_cast<int*>(q); }  // negative: cast operand = other, not readRaw
