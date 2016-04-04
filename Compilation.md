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

[[Parsing]]
