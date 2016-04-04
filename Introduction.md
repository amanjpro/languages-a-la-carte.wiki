## Introduction

Sana is a language framework, to facilitate implementing new languages. Sana
implements the concept of languages à la carte, which is proposed by Amanj
Sherwany and Nate Nystrom.

This framework enables programming languages to be built on top of already
existing languages. One can compose a complex programming languages from
two simpler ones. With this framework, it is also possible to reuse an existing
programming language partially and left out the features that are not needed
for the new programming language.



## Overview

This project is structured as follows:

- **framework:** contains the necessary bits to implement languages à la carte.
  This directory interests those developers who want to develop the foundations
  of this approach.
- **macro:** macros to ease using this framework is defined here. Like the
  previous directory, this only interests the developers of this framework.
- **testLang:** implements a simple language to test the concept of languages à
  la carte.
- **tiny:** this is the base of all languages that are built using this framework.
  Developers using this framework to implement new languages or language features
  use this sub-project either directly or indirectly.
- **calcj, primj, brokenj, arrayj, ooj, arrooj, robustj, dynj, ppj, modulej
  and dcct:** these are languages that are implemented using this framework, and
  they can be reused to implement more languages and language features. They are
  covered in detail the subsequent sections.
- **tests:** tests are found here.
- **project:** build description is here.

## The General Design

### Abstract-Syntax Trees (AST)

Every language has its own set of abstract-syntax trees (AST). In Sana,
abstract syntax-trees are mostly immutable. The ASTs are solely designed to
store information about the shape of a tree (program), but nothing beyond that.
For example, there is no dedicated field for position or type. The motivation
behind this decision is to make the trees as extensible as possible.

The only mutable part of tree nodes, is the attributes field which should never
be accessed directly, it is used to extend trees with new fields (i.e. it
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
In Sana the name of AST trees that are supposed to be instantiated (like
ValDef, ClassDef and Ident) end by Api (for example ValDefApi, ClassDefApi and
IdentApi). But the trees that are not supposed to be instantiated directly
(like Expr and Tree) do not end with Api.
```

### Symbols

Name resolution is done with the help of symbols and symbol tables. Symbols
like trees are meant to be extensible, but unlike trees they are mutable.
Symbols store informations like lexical owners and types. The hierarchy of
the symbols is shown below:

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


## Compilation

Sana like traditional compilers has a number of compilation passes (compilation
phases). Each compilation pass is responsible of a single action, for example
_namer_ is responsible of name resolution, _typer_ is responsible of type
checking. In Sana a compilation pass is called **phase family**. A phase family
can transform ASTs, called **transformation family**; or simply just perform
some checks, called **checker family**.

Each phase family consists of a number of **phase components**. Each phase
component is responsible of performing an action on a single type of ASTs.  For
example, a phase component for type-checking variable definitions, another one
for type-checking methods and so on. Like phase families, phase components can
either transform ASTs (**transformation component**), or perform type-checking
only (**checker component**). Any set of phase components can be combined to
form a phase family. The below table shows the relationship between AST types
and phase families in Sana framework. A marked intersection cell between a
phase family and an AST type is a phase component.

| AST       | namer     | typer     | codegen   |
|:----------|:---------:|:---------:|:---------:|
| lambda    |     X     |     X     |     X     |
| variable  |     X     |     X     |     X     |
| literal   |           |           |     X     |
| class     |     X     |     X     |     X     |

A language in Sana, called **language module**, can have any number of phase
families and phase components.

## Parsing

Sana can be used with any parsers, in fact it does not have any special support
for any parsers. The available language modules all use _ANTLR 4_, but using
parsers generated with tools other than ANTLR should be straight forward.


## Available Language Modules

#### tiny

This is a simple language module which introduces the base components of the
Sana framework. This language has no phase family and it only introduces the
most basic AST types. This language module is language agnostic. The ASTs that
are defined in this language module are as follows.

[[resources/diagrams/tiny-trees.png|float]]

#### calcj

This language module is builds on top of _tiny_. It introduces all primitive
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
`Block` are `For`. The reason `Block` and `For` define their own symbols is
because they define new lexical scopes. The solid nodes in the following
diagram shows the added AST types by this language module.

[[resources/diagrams/primj-trees.png|float]]

This phase introduces _symbol assigner_ phase family to assign symbols to trees
that define new symbols and assign lexical owners to every trees. Then the
_namer_ phase runs and binds the uses to definitions. Then the _typer_ phase
runs performs type-checking. The last phase is _shape checking_ to validate the
shape of the tree. For example, shape checking rules out a parameter that have
_right-hand side_.

#### dcct
To be added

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
is performed, this phase important to type-check the guards of case statements.
At this point, the typer phase is executed which rules out invalid programs.
Then, shape-checker, label-checker and jump-checker phases are followed. Then,
another check is performed to rule out forward referencing, called
forward-ref-checker, which is followed by constructor-checker to validate the
correctness of constructors. And finally, a flow-analyzer is run to check
against the usage of uninitialized variables and unreachable statements.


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

This language module builds on top of _ppj_ and adds import statements. The
solid nodes in the following diagram shows the added AST types by this module.

[[resources/diagrams/modulej-trees.png|float]]

This language module has all the compilation phases as _ppj_. This module
implements all the features introduced by `Java 1.0`. The following diagram
shows the relationship between the language modules in Sana.

[[resources/diagrams/language-modules.png|float]]


## Directory Structure

Since Sana framework is very complex in nature, and many seemingly related
parts are located in different sub-projects (due to the nature of languages à
la carte), we have established a convention for the directory structure. Here
we present the convention followed by Sana, and it is advisable to follow it
whenever possible.


Note that not all sub-projects have all the directories mentioned bellow, as
not all of the sub-projects need all of them.

  * **antlr4:** The `ANTLR v4` grammar specification is placed here.
  * **java:** If there is any Java source, should go here.
  * **scala:** All Scala code is put under this directory
    - **ast:** Every AST related class go here, which includes:
      * **augmenters:** tree augmenters are placed here
      * _files_ AST types, AST copiers, AST factories, AST extractors,
        constatnt type definitions, utility classes for ASTs.
    - **names:** everything related to names and standard names.
    - **symbols:** symbols and utility classes for symbols
    - **types:** types and utility classes for types
    - **errors:** error codes and error reporters
    - **modifiers:** everything related to flags
    - **phases:** phase families go here
    - **settings:** everything related to command line argument parser goes here
    - **source:** everything related to the source code goes here
    - **debug:** everything related to debugging goes here
    - **parsers:** everything related to parsing goes here
    - **namers:** namer and symbol-assigner components go here
    - **typechecker:** everything related to type-checking and AST validity
      checking go here, like: def-typers, typers, shape-checkers and others.
    - **eval:** constant-folding components are here.

## Utility Classes

ASTs, types and symbols have utility classes named TreeUtils, TypeUtils and
SymbolUtils respectively. They contain various utility methods to compute
information. Most of the language modules extend these three classes to
specialize them for their own uses.

These utility classes are imported statically, that means if you wanted to
override a method in them, you need to override all the components of your
language module that uses the overridden method, to point to the new method.

## Creating and Copying Trees

All the concrete AST trees presented in Sana are private to their packages,
that is to enforce using factories for creating them. Every tree has its own
factory which simply adds mk to the name of the tree in question, for example
the factory method for `Ident` is called `mkIdent`.

Trees should only be duplicated (or copied) using the copier methods ---copiers
make sure that all attributes attached to a tree is also copied. Every tree has
a copier with copy added to the name of the tree, for example the name for
`Ident` copier is `copyIdent`.

## Adding New Attributes to Trees

Trees have attributes, attributes are used to store information that are not
part of the shape of the tree, but they are still important information to
store.


Let's say we want to add `isTyped` attribute (or field) to UseTrees. First we
create `ast/AugmentedUseTree.scala` and write:

```scala
trait AugmentedUseTree {
  val tree: UseTree

  // the getter
  def isTyped: Boolean =
    tree.attributes
      .get('isTyped)
      .map(_.asInstanceOf[Boolean])
      .getOrElse(false)

  // the setter
  def isTyped_=(flag: Boolean): Unit =
    tree.attributes = tree.attributes + ('isTyped -> flag)
}
```

Then, `ast/Implicits.scala` is created for the implicit class.

```scala
object Implicits {
  implicit class AugmentedUseTreeImpl(val tree: UseTree) extends AugmentedUseTree
}
```

Whenever we want to use this newly added attribute, we need to import the
contents of the `Implicits` object.

## Adding New AST Types
Adding a new AST should always be a hard decision to make. As long as there is
an AST that can express the information in hand, creating a new tree type
should be avoided. Reusing an already available tree type is advisable, so we
can reuse all the phase components available for that tree.

Let's say we want to add a tree to represent Java's _enhanced for-syntax_, we
first add an AST type:

```scala
// this should be placed in ast/trees.scala
trait EnhancedForApi extends Expr { // hence the trailing Api in the name
  def valdef: ValDefApi
  def collection: UseTree
  def body: Expr

  // bottomUp is a method to traverse the tree bottom-up and apply
  // a function on it.
  def bottomUp[R](z: R)(f: (R, Tree) => R): R = {
    val r1 = valdef.bottomUp(z)(f)
    val r2 = collection.bottomUp(r1)(f)
    val r3 = body.bottomUp(r2)(f)
    f(r3, this)
  }
}

// hence the access modifier of the concrete implementation
protected[ast] class EnhancedFor(val valdef: ValDefApi,
  val collection: UseTree, body: Expr) extends EnhancedFor

```

Then, a factory should be created for this AST type.

```scala
// this should be placed in in ast/TreeFactories.scala

// We use trait-object couple to achieve maximum extensibility
trait TreeFactories extends modulej.ast.TreeFactories {
  def mkEnhancedFor(valdef: ValDefApi, collection: UseTree,
    body: Expr, pos: Option[Position] = None,
    symbol: Option[Symbol] = None, owner: Option[Symbol]): EnhancedForApi = {
    val res = new EnhancedFor(valdef, collection, body)
    pos.foreach(res.pos = _)
    symbol.foreach(res.symbol = _)
    owner.foreach(res.owner = _)
    res
  }
}
object TreeFactories extends TreeFactories
```

Then, a copier should be created:

```scala
// this should be placed in in ast/TreeCopiers.scala

// We use trait-object couple to achieve maximum extensibility
trait TreeCopiers extends modulej.ast.TreeCopiers {
  def copyEnhancedFor(template: EnhancedForApi)
    (valdef: ValDefApi = template.valdef,
    collection: UseTree = template.collection,
    body: Expr = template.body): EnhancedForApi = {
    val res = TreeFactories.mkEnhancedFor(valdef, collection, body)
    copyProperties(template, res)
    res
  }
}
object TreeCopiers extends TreeCopiers
```

At last, the extractor is created:
```scala
// this should be placed in ast/extractors.scala

// We use trait-object couple to achieve maximum extensibility
trait TreeExtractors extends modulej.ast.TreeExtractors {
  trait EnhancedForExtractors {
    def unapply(efor: EnhancedForApi): Option[(ValDefApi, UseTree, Expr)] =
      efor match {
        case null                     =>
          None
        case _                        =>
          Some((efor.vadlef, efor.collection, efor.body))
      }
  }
}
object TreeExtractors extends TreeExtractors {
  // instanciate all previously defined extractors

  val EnhancedFor = new EnhancedForExtractors {}
}
```

Now, the newly available AST tree is ready to be used.

## Transformation Model

To understand phase components and families, it is essential to start with the
general design model of phases in Sana.  Phse components are partial functions
that have an extra method referred to as _family method_. Family method
delegates the inputs that its containing phase component cannot handle to other
phase components in the same family. Family method has the same signature as
the partial function containing it. Since we want the family method to be
extensible and independent on any other components, phase components cannot
implement them. Instead, the phase component delegates it to a method
implemented in a phase family, called _family method_ again.  The family method
of a phase family chains all the partial functions (i.e. phase components)
using `orElse` method to compute the result. For this reason, every language
module must have its own set of phase families.  Using macros implementing a
new family is very easy, as shown later.

### Phase Components

Phase components are either _transformation components_ or _checker
components_.  Checker components need to implement a trait called
`CheckerComponent`, while transformation components need to implement
`TransformationComponent`. As their names suggest, checker components can
perform validity checks only, while the transformation components can transform
ASTs too. Transformation components take a parameter of type `T` and return a
value of type `R`, while checker components take a parameter of type `T` and
return `Unit`. Both `TransformationComponent` and `CheckerComponent` extend a
trait called `PhaseComponent`, which defines a method called `family`, to link
all instances of `PhaseComponent`s together.  The listing below shows
the typer component for the _enhanced for_ defined earlier.

```scala
// placed in typechecker/typers.scala

// TyperComponent which is defined in calcj/typechecker/typers.scala
// is a transformation component to perform type checking.
// TyperComponent is a trait that defines a method called "typed", which
// is responsible of typechecking all the trees that have a typer component.


@component
trait EnhancedForTyperComponent extends TyperComponent {
  (efor: EnhancedForApi) => {
    val valdef     = typed(efor.valdef)
    val collection = typed(efor.collection)
    val body       = typed(efor.body)

    // enhanced-for related type-checking is emitted here


    TreeCopiers.copyEnhancedFor(efor)(...) // update the subtrees of efor
  }
}
```

In Sana there is a trait for typer components, the trait introduces an abstract
method called `typed`, which becomes an alias for the `family` method in the
typer family. We  have implemented type-checking to `EnhancedFor`.  Base on the
function value defined in the body of phase component traits, `component` macro
can generate both `apply` and `isDefinedAt` abstract methods found in Scala's
`PartialFunction`.

Sometimes, one needs to pass around an environment while performing some checks
or transformations. `component` macro has support for this, the syntax is
fairly similar to the above example, the only difference is in the macro
application used. The below listing shows a phase component for partial
evaluation for EnhancedFor, which passes around an environment.

```scala
@component(tree, eval)
trait EnhanedForPartialEvaluationComponent extends PartialEvaluationComponent {
  (efor: EnhancedForApi) => {
    // code elided
  }
}
```

In the first line of the above listing, _tree_ and _eval_ are two local
variables and their scope is the body of the function value defined in the body
of the above phase component trait. It basically expands to:

```scala
trait EnhanedForPartialEvaluationComponent extends PartialEvaluationComponent {
  // let's suppose that the partial environment takes a pair of Tree and Env,
  // and returns a pair of Tree and Env
  def apply(in: (Tree, Env)): (Tree, Env) = {
    val (tree, eval) = in
    val fun = (efor: EnhancedForApi) => {
      // code elided
    }
    fun(tree)
  }

  def isDefinedAt(in: (Tree, Env)): Boolean = // code elided
}
```


### Transformation Families

A phase family has a list of all possible phase components for the family that
it defines. In our case, each typer component provides an abstract
`family` method to type-check all possible expressions. To implement it, we
simply delegate the method to the `family` method defined in
typer family, as shown in the following listing:


```scala
trait TyperFamily extends TransformationFamily[Tree, Tree] {
  self => // this self reference is used by the macro, do not leave it out

  def components: List[PartialFunction[Tree, Tree]] =
    // this is a macro to generate concrete components
    generateComponents[Tree, Tree](
      "EnhancedFor",    // the name of all trees that we need to include in
                        // this family

      "TyperComponent", // the name of the component trait
                        // make sure that the name of a tree followed by the
                        // name of the component trait is the same as the name
                        // of the component for that specific tree.

      "typed",          // the family method name

      ""                // Do we need to exclude any components from this
                        // expansion? this is useful if we use a single String
                        // for all the possible trees in the family and reuse
                        // it over and over again.
                        // See primj/PrimjNodes.scala and
                        // primj/typechecker/shapechecker.scala
      )

  def typed: Tree => Tree = family // the typed method of this family is an
                                   // alias of the family method in PhaseFamily
}

object TyperFamily extends TyperFamily
```

The `family` method of component classes call the `family` method defined in
the outer trait (i.e. the TyperFamily trait). On the other hand, the outer
`family` method of the PhaseFamily combines all the components using
`orElse` and calls the input on the resulting partial function. If there
is no component that can handle the input `MatchError` exception is
thrown.


### Adding New Phases

In the previous sections we have added components to already existing phases.
We can at any point add new compilation phases to our compiler. A new phase can
perform AST transformation or some form of type-checking.

To add a new phase, we first must agree on the signature of the family method
of the phase, for example for the typer phase we specify on the signature of
the family method to take a `Tree` and return a `Tree`. Then, we need to
specialize the name of the family method, in the case of Sana's typer it is
`typed`. And finally, give the common name of the components of this phase. In
our typer example it is `TyperComponent`.

```scala
  trait TyperComponent extends TransformationComponent[Tree, Tree] {
    def typed(tree: Tree): Tree
  }
```

## Creating a Language Module

Creating a language module is fairly straightforward and mechanical. Every
language module should agree on all the syntax components that it will provide,
and instantiate all the phases that a module will have. For more information
please refer to: `primj/Compiler.scala`, `primj/Main.scala`, `primj/phases` and
`primj/PrimjNodes.scala`.

## Contributing

1. Fork it!
2. Join us on freenode: #sanacompiler
3. Experiment with the module system of Sana
4. Play with Sana more and implement a language feature on top of an existing language.
4. Report bugs
