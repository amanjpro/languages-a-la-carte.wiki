#### tiny

This is a simple language module which introduces the base components of the
Sana framework. This language has no phase family and it only introduces the
most basic AST types. This language module is language agnostic. The ASTs that
are defined in this language module are as follows.

[[resources/diagrams/tiny-trees.png|float]]

#### calcj

This language module is built on top of _tiny_. It introduces all primitive
arithmetic and logic operations of Java. It also introduces primitive data
types. The solid nodes in the following diagram is the trees that are defined
in this language module.

[[resources/diagrams/calcj-trees.png|float]]

The only phase family introduced in this language module is typer for type
checking.

#### primj

This language module builds on top of _calcj_ and introduces functions,
variables, block statements, for loop, while loop, do-while loop, if-else
statements, ternary (conditional) expressions, return statements, assign
statements and function application. This is the first language which
introduces mutability and defines and uses names. Names are defined by both
`MethodDef` and `ValDef` and used by `Ident` and `TypeUse`. AST types in this
language module that can define a new symbol are: `MethodDef`, `ValDef`,
`Block` and `For`. The reason `Block` and `For` define their own symbols is
because they define new lexical scopes. The solid nodes in the following
diagram shows the added AST types by this language module.

[[resources/diagrams/primj-trees.png|float]]

This phase introduces _symbol assigner_ phase family to assign symbols to trees
that define new symbols and assign lexical owners to every trees. Then the
_namer_ phase runs and binds the uses to definitions. Then the _typer_ phase
runs performs type-checking. The last phase is _shape checking_ to validate the
shape of the tree. For example, shape checking rules out a parameter that have
_right-hand side_.

#### brokenj

This language module builds on top of _primj_ and introduces switch statements,
break statements, continue statements and labeled statements. The solid nodes
in the following diagram shows the added AST types by this language module.

[[resources/diagrams/brokenj-trees.png|float]]

This module has all the compilation phases that have been introduced by _primj_
and adds two more checks that are meant to run after shape-checking. The first
added phase is label-checker to check the validity of labeled statements. The
other added phase is jump-checker which checks the validity of continue and
break statements.

#### arrayj

This language module is based on top of _brokenj_, and introduces array
initializers, array accesses, array creation statements and array types.
`ArrayTypeUse` is a subtype of `UseTree` to indicate that the type is being
used is actually an array. The solid nodes in the following diagram is the
added trees by this language module.

[[resources/diagrams/arrayj-trees.png|float]]

This language module does not add any new compilation phases.

#### ooj

This module builds on top of _brokenj_ and introduces: classes, fields,
methods, constructors, qualified names, super and this references, new
statements, null references and packages, the concept of compilation units.
This language in this module is object-oriented and it has method overloading.
The AST types that define new symbols are: `ClassDef`, `PackageDef`,
`CompilationUnit`, `MethodDef`, `ValDef`, `For`, `Block`. The AST types that
can use symbols are: `Ident`, `Select`, `TypeUse`. This solid nodes in the
following diagram are the added AST types by this language module.

[[resources/diagrams/ooj-trees.png|float]]

Compilation process in this module is more complicated than previous ones. It
also starts by symbol-assigner phase, which follows by namer phase. Then a new
phase is introduced called def-typer which assigns type to the top-level trees
like classes, fields, constructors and methods. Then a simple constant-folding
is performed, this phase is important to type-check the guards of case
statements.  At this point, the typer phase is executed which rules out invalid
programs.  Then, shape-checker, label-checker and jump-checker phases are
followed. Then, another check is performed to rule out forward referencing,
called forward-ref-checker, which is followed by constructor-checker to
validate the correctness of constructors. And finally, a flow-analyzer is run
to check against the usage of uninitialized variables and unreachable
statements.

#### dcct

Short for Data-centric Cloud Types is a programming language that facilitates
specifying different consistency policies for distributed programs. It
introduces the solid nodes shown in the following diagram:

[[resources/diagrams/dcct-trees.png|float]]

This language module does not add any new compilation phases.


#### arrooj

This language introduces a new object-oriented language by composing `ooj` with
`arrayj`. The compilation process is similar the compilation process of `ooj`.

#### robustj

Robustj introduces exception handling to _arrooj_, it introduces: try-catch,
throw statements, and methods with throws clause. The solid nodes in the
following diagram are the added AST types by this language module.

[[resources/diagrams/robustj-trees.png|float]]

This phase has all the compilation phases as _arrooj_ and adds a phase to the
correctness check exceptions.

#### dynj

This language module builds on top of _robustj_ and adds `instanceof` binary
operation. It has all the compilation phases as _robustj_.

#### ppj

This language module builds on top of _dynj_ and adds synchronized blocks. The solid
nodes in the following diagram shows the added AST types by this module. This
language module has all the compilation phases as _dynj_.

[[resources/diagrams/ppj-trees.png|float]]

#### modulej

This language module builds on top of _ppj_ and adds import statements and
compilation units with import statements. The solid nodes in the following
diagram shows the added AST types by this module.

[[resources/diagrams/modulej-trees.png|float]]

This language module has all the compilation phases as _ppj_. This module
implements all the features introduced by `Java 1.0`.

#### guod

This language module does not add any new AST nodes, but adds compilation
phases to emit Java bytecode. This module builds on _modulej_.

#### oberon-0

This module is built on top of _arrooj_, and implements oberon-0 language. The
module adds the solid nodes in the following diagram:


[[resources/diagrams/oberon0-trees.png|float]]

The following diagram shows the relationship between the language modules in
Sana.

[[resources/diagrams/language-modules.png|float]]
