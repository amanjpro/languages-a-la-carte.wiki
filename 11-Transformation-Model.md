To understand phase components and families, it is essential to start with the
general design model of phases in Sana. Phase components are partial functions
that have an extra method referred to as _family method_. Family method
delegates the inputs that its containing phase component cannot handle to other
phase components in the same family. Family method has the same signature as
the partial function containing it. Since we want the family method to be
extensible and independent on any other components, phase components cannot
implement them. Instead, the phase component delegates it to a method
implemented in a phase family, called _family method_ again.  The family method
of a phase family chains all the partial functions (i.e. phase components) and
picks the right one to process the input. For this reason, every language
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
typer family. We  have implemented type-checking to `EnhancedFor`.  Based on the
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
  // let's suppose that the partial evaulation component takes a pair of Tree
  // and Env, and returns a pair of Tree and Env
  def apply(in: (Tree, Env)): (Tree, Env) = {
    val (tree, eval) = in
    val fun = (efor: EnhancedForApi) => {
      // code elided
      ...
    }
    fun(tree)
  }

  def isDefinedAt(in: (Tree, Env)): Boolean = ... // code elided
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
`family` method of the PhaseFamily combines all the components together and
calls the input on the right partial function. If there is no component that
can handle the input `MatchError` exception is thrown.

To avoid throwing `MatchError`, one can implement the default action of a family
and handle the erroneous case like:

```scala
trait TyperFamily extends TransformationFamily[Tree, Tree] {
  override default: Tree => Tree = { case t => t }

  ...
  // rest of the class
}
```



