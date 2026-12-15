// The byte-code interpreter must reject a Slang 202c module whose non-void function
// can fall off its end, instead of running it and reading an unspecified value.

//TEST:INTERPRET(filecheck=CHECK):

#language slang 202c

int f(int x)
{
    if (x > 0)
        return 1;
}

void main()
{
    printf("f(-1)=%d\n", f(-1));
}

// CHECK-NOT: result code = 0
// CHECK: E41009
// CHECK: non-void function must return in all cases for Slang 202c or later
// CHECK-NOT: f(-1)=
