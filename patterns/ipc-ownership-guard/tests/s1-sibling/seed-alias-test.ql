import cpp
import VariantModel

from FunctionCall fc
where isSeedSourceCall(fc) or isSeedSinkCall(fc)
select fc.getTarget().getName(), "seed-alias"
