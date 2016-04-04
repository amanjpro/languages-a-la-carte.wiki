All the concrete AST trees presented in Sana are private to their packages,
that is to enforce using factories for creating them. Every tree has its own
factory which simply adds mk to the name of the tree in question, for example
the factory method for `Ident` is called `mkIdent`.

Trees should only be duplicated (or copied) using the copier methods ---copiers
make sure that all attributes attached to a tree is also copied. Every tree has
a copier with copy added to the name of the tree, for example the name for
`Ident` copier is `copyIdent`.

[[Adding-New-Attributes-to-Trees]]
