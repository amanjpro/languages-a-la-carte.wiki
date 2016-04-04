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


