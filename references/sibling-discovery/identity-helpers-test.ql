// references/sibling-discovery/identity-helpers-test.ql
import cpp
import SiblingIdentity

from Function f
where f.getName() = "ReadUint64"
select
  declarationKind(f),
  namespaceQualifiedName(f),
  declaringTypeQualifiedName(f),
  orderedParameterTypes(f),
  memberThisType(f),
  refQualifier(f),
  declarationRelativeFile(f),
  declarationStartLine(f),
  declarationStartColumn(f)
