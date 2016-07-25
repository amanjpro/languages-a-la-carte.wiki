This project is structured as follows:

- **tiny:** this is the base of all languages that are built using this
  framework.  It contains necessary bits to implement languages à la carte,
  macros to ease using this framework, and basic compiler infrastructure like
  the supertype of all trees, types and symbol.  Developers using this
  framework to implement new languages or language features use this
  sub-project either directly or indirectly.
- **testLang:** implements a simple language to test the concept of languages à
  la carte.
- **calcj, primj, brokenj, arrayj, ooj, arrooj, robustj, dynj, ppj, modulej,
  guod, oberon0 and dcct:** these are languages that are implemented using this
  framework, and they can be reused to implement more languages and language
  features. They are covered in detail the subsequent sections.
- **tests:** tests are found here.
- **project:** build description is here.
