Trees have attributes, attributes are used to store information that are not
part of the shape of the tree, but they are still important information to
store.


Let's say we want to add `isTyped` attribute (or field) to UseTrees. First we
create `ast/augmenters/AugmentedUseTree.scala` and write:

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

Please note that adding attributes to Symbols follows the same convention.
