main: diagrams preview

preview: compile
	open $(wildcard resources/html/*.html)

compile: *.md
	./renderer.rb $(wildcard *.md)

diagrams: resources/dot/*.dot
	dot -Tpng resources/dot/trees.dot -o resources/diagrams/trees.png
	dot -Tpng resources/dot/symbols.dot -o resources/diagrams/symbols.png
	sfdp -Tpng resources/dot/def-use-tree.dot -o resources/diagrams/def-use-tree.png
	dot -Tpng resources/dot/tiny-trees.dot -o resources/diagrams/tiny-trees.png
	dot -Tpng resources/dot/calcj-trees.dot -o resources/diagrams/calcj-trees.png
	dot -Tpng resources/dot/primj-trees.dot -o resources/diagrams/primj-trees.png
	dot -Tpng resources/dot/brokenj-trees.dot -o resources/diagrams/brokenj-trees.png
	dot -Tpng resources/dot/arrayj-trees.dot -o resources/diagrams/arrayj-trees.png
	dot -Tpng resources/dot/ooj-trees.dot -o resources/diagrams/ooj-trees.png
	dot -Tpng resources/dot/dcct-trees.dot -o resources/diagrams/dcct-trees.png
	dot -Tpng resources/dot/robustj-trees.dot -o resources/diagrams/robustj-trees.png
	dot -Tpng resources/dot/ppj-trees.dot -o resources/diagrams/ppj-trees.png
	dot -Tpng resources/dot/modulej-trees.dot -o resources/diagrams/modulej-trees.png
	dot -Tpng resources/dot/oberon0-trees.dot -o resources/diagrams/oberon0-trees.png
	dot -Tpng resources/dot/language-modules.dot -o resources/diagrams/language-modules.png

clean:
	rm resources/html/*.html

