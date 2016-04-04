ASTs, types and symbols have utility classes named TreeUtils, TypeUtils and
SymbolUtils respectively. They contain various utility methods to compute
information. Most of the language modules extend these three classes to
specialize them for their own uses.

These utility classes are imported statically, that means if you wanted to
override a method in them, you need to override all the components of your
language module that uses the overridden method, to point to the new method.
