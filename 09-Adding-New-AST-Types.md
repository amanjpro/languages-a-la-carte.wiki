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


