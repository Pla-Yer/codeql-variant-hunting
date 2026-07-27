/**
 * Q5 exposure inventory: enumerate pointee types observed at the generic seed
 * cast and state whether the cast came from an instantiated template.
 *
 * Do not infer exploitability or a type property from this result alone.
 */
import cpp
import VariantModel

string instantiationKind(ReinterpretCast cast) {
  exists(Element e | cast.isFromTemplateInstantiation(e)) and result = "template-instantiation"
  or
  exists(Element e | cast.isFromUninstantiatedTemplate(e)) and result = "uninstantiated-template"
  or
  not exists(Element e | cast.isFromTemplateInstantiation(e)) and
  not exists(Element e | cast.isFromUninstantiatedTemplate(e)) and
  result = "ordinary"
}

from ReinterpretCast cast, PointerType pointerType, Type pointee
where
  isSeedCast(cast) and
  pointerType = cast.getType().getUnspecifiedType() and
  pointee = pointerType.getBaseType().getUnspecifiedType()
select cast,
  pointee,
  pointee.toString(),
  instantiationKind(cast),
  cast.getLocation().getFile().getRelativePath(),
  cast.getLocation().getStartLine(),
  "type-exposure-only"
