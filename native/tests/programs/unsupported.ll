target triple = "x86_64-unknown-linux-gnu"
declare i64 @external(i64)
define i64 @call_case(i64 %a) {
entry:
  %r = call i64 @external(i64 %a)
  %out = add i64 %r, %a
  ret i64 %out
}
