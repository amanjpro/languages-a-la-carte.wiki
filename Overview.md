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

[[Trees,-Symbols-and-Types]]
