### Abstract-Syntax Trees (AST)

In Sana, every language has its own set of abstract-syntax trees (AST).
Abstract syntax-trees are mostly immutable. The ASTs are solely designed to
store information about the shape of a tree (program), but nothing beyond that.
For example, there is no dedicated field for position or type. The motivation
behind this decision is to make the trees as extensible as possible.

The only mutable part of tree nodes, is the `attributes` field which should
never be directly accessed. It is used to extend trees with new fields (i.e. it
implements the concept of open-classes). This is discussed in detail in a later
section.

The following diagram shows the hierarchy of the basic tree types provided by
this framework.

[[resources/diagrams/trees.png|float]]


- **Tree:** is the parent of all AST trees
- **NamedTree:** is the parent of all trees that have a name field, like
  _variables_ and _identifiers_.
- **DefTree:** is the parent of all trees that define new names, like
  _classes_, _variables_ and _methods_.
  - **TypeTree:** for trees that define new types, like: _classes_.
  - **TermTree:** for trees that define new terms, like: _variables_,
    _methods_ and _packages_.
- **UseTree:** is the parent for all trees that use defined trees, like
  _variable accesses_, _type accesses_ and _field selections_.
- **Expr:** the parent of all other expressions and statements.


The following diagram shows the relation between _DefTree_ and _UseTree_.

[[resources/diagrams/def-use-tree.png|float]]

In the above diagram, the pink nodes are the nodes that define new names. The
cyan ones are the trees that point to the names (use the names) that have
already been defined by the _DefTrees_. The rectangular nodes are the examples
of types and terms. The solid arrows mean "inherited-by", the dashed arrows
mean "define" and the dotted arrows mean "use". As per the above diagram,
_Select_ can be used to either point to type names or term names.

```
In Sana the name of AST trees that are concrete types and expected to be
instantiated (like ValDef, ClassDef and Ident) end by Api (for example
ValDefApi, ClassDefApi and IdentApi). But the trees that are not concrete and
not expected to be instantiated directly (like Expr and Tree) do not end with
Api.
```

### Symbols

Name resolution is done with the help of symbols and symbol tables. Symbols
like trees are meant to be extensible, but unlike trees they are mutable.
Symbols like trees implement the concept of open-classes and have `attribute`
field.  Symbols store informations like lexical owners and types. The hierarchy
of the symbols is shown below:

[[resources/diagrams/symbols.png|float]]

- **Symbol:** is the parent of all symbols
- **TypeSymbol:** the parent of the symbols of _TypeTree_ trees.
- **TermSymbol:** the parent of the symbols of _TermTree_ trees.
- **ScopeSymbol:** is the parent of all symbols of trees that introduce a new
  lexical scope and are not _DefTrees_, like _block statements_.

The trees that define symbols are: _TypeTrees_, _TermTrees_ and the trees that
define a new lexical scope. The trees that use symbols are _UseTrees_.


### Types

Types are used to represent the type information of trees. Every tree and
symbol can have a type.
