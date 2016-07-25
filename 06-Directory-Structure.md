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
    - **codegen:** code-generation components and classes go here.
