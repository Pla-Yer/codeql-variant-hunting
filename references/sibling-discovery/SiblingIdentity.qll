// references/sibling-discovery/SiblingIdentity.qll
// L0 generic total identity helpers. NO profile/domain vocabulary.
// Every helper is TOTAL: returns a sentinel ("", 0) when the underlying
// entity is absent, so a select column never drops a row.
import cpp

string callsiteRelativeFile(FunctionCall fc) {
  if exists(fc.getLocation().getFile().getRelativePath())
  then result = fc.getLocation().getFile().getRelativePath()
  else result = "<no-relative-path>"
}

string declarationKind(Function f) {
  if f.hasDeclaringType() then result = "member" else result = "free"
}

string namespaceQualifiedName(Function f) {
  if exists(f.getNamespace())
  then result = f.getNamespace().getQualifiedName()
  else result = ""
}

string declaringTypeQualifiedName(Function f) {
  if f.hasDeclaringType()
  then result = f.getDeclaringType().getQualifiedName()
  else result = ""
}

string orderedParameterTypes(Function f) {
  if f.getNumberOfParameters() = 0
  then result = ""
  else result = concat(int i |
    i = [0 .. f.getNumberOfParameters() - 1]
  |
    f.getParameter(i).getType().toString(), "" order by i
  )
}

string memberThisType(Function f) {
  if f instanceof MemberFunction and exists(f.(MemberFunction).getTypeOfThis())
  then result = f.(MemberFunction).getTypeOfThis().toString()
  else result = ""
}

string refQualifier(Function f) {
  if f instanceof MemberFunction and f.(MemberFunction).isLValueRefQualified()
  then result = "lvalue"
  else if f instanceof MemberFunction and f.(MemberFunction).isRValueRefQualified()
  then result = "rvalue"
  else result = "none"
}

string declarationRelativeFile(Function f) {
  if exists(f.getLocation().getFile().getRelativePath())
  then result = f.getLocation().getFile().getRelativePath()
  else result = ""
}

int declarationStartLine(Function f) {
  if exists(f.getLocation().getStartLine())
  then result = f.getLocation().getStartLine()
  else result = 0
}

int declarationStartColumn(Function f) {
  if exists(f.getLocation().getStartColumn())
  then result = f.getLocation().getStartColumn()
  else result = 0
}
