main: compile preview

preview: compile
	open $(wildcard *.html)

compile: ${ARGS}
	./renderer.rb ${ARGS}

clean:
	rm *.html

