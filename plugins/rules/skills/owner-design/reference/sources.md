# Sources of the catalog's prior art

A citation with no page listed here was not checked and does not belong in the catalog.

The pages each Prior art citation in the design principle catalog (`rules:owner-design`) was
checked against on 2026-12-10, by entry. The citations are pointers; the catalog never describes
or quotes a source, and where a source and the owner's rule differ, the rule wins.

Code Complete 2 citations were checked against the publisher's sample pages (table of contents
and chapter 5), the same file under every entry: https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf

### Good architecture simplifies implementation and maintenance
- Managing complexity as software's primary technical imperative (McConnell, Code Complete 2,
  ch. 5, 5.2 "Software's Primary Technical Imperative: Managing Complexity"):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf
- Design Stamina Hypothesis (Fowler, bliki):
  https://martinfowler.com/bliki/DesignStaminaHypothesis.html

### Make the failure class impossible
- Make illegal states unrepresentable (Minsky, "Effective ML Revisited"):
  https://blog.janestreet.com/effective-ml-revisited/
- Parse, don't validate (King):
  https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/
- Shotgun Surgery (Fowler, Refactoring, 2nd ed., ch. 3 "Bad Smells in Code", table of contents):
  https://www.informit.com/store/refactoring-improving-the-design-of-existing-code-9780134757711

### Guarantees, strongest first
- Fail Fast (Shore, IEEE Software): https://martinfowler.com/ieeeSoftware/failFast.pdf
- Defensive Programming (McConnell, Code Complete 2, ch. 8):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf
- Parse, don't validate (King):
  https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/

### Depend on abstractions across boundaries
- Dependency Inversion Principle (Martin, "The Principles of OOD"):
  http://butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod
- Ports and Adapters (Cockburn, "Hexagonal Architecture"):
  https://alistair.cockburn.us/hexagonal-architecture/
- Gateway (Fowler, PoEAA): https://martinfowler.com/eaaCatalog/gateway.html
- Separated Interface (Fowler, PoEAA): https://martinfowler.com/eaaCatalog/separatedInterface.html
- Keep Coupling Loose (McConnell, Code Complete 2, ch. 5, 5.3):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf

### Deep module
- Deep and shallow modules (Ousterhout, A Philosophy of Software Design):
  https://web.stanford.edu/~ouster/cgi-bin/aposd.php (book and author confirmed on the author's
  page; the chapter title on deep modules was not confirmed on a primary page)
- Hide Secrets (Information Hiding) and Aim for Strong Cohesion (McConnell, Code Complete 2,
  ch. 5, 5.3): https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf

### Altitude tree
- Composition Root, for step 4 (Seemann): https://blog.ploeh.dk/2011/07/28/CompositionRoot/

### DRY and SOLID
- DRY (Hunt and Thomas, The Pragmatic Programmer, table of contents, "DRY—The Evils of
  Duplication"): https://pragprog.com/titles/tpp20/the-pragmatic-programmer-20th-anniversary-edition/
- Single Responsibility Principle (Martin, "The Principles of OOD"):
  http://butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod
- Duplicated Code and Divergent Change (Fowler, Refactoring, 2nd ed., ch. 3, table of contents):
  https://www.informit.com/store/refactoring-improving-the-design-of-existing-code-9780134757711
- Beck Design Rules (Fowler, bliki): https://martinfowler.com/bliki/BeckDesignRules.html
- Yagni (Fowler, bliki): https://martinfowler.com/bliki/Yagni.html

### Policy leaks
- Toggle Router (Hodgson, "Feature Toggles", martinfowler.com):
  https://martinfowler.com/articles/feature-toggles.html
- Special Case (Fowler, PoEAA): https://martinfowler.com/eaaCatalog/specialCase.html

### Built for extension
- Open-Closed Principle (Martin, "The Principles of OOD"):
  http://butunclebob.com/ArticleS.UncleBob.PrinciplesOfOod
- Identify Areas Likely to Change (McConnell, Code Complete 2, ch. 5, 5.3):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf
- Speculative Generality (Fowler, Refactoring, 2nd ed., ch. 3, table of contents):
  https://www.informit.com/store/refactoring-improving-the-design-of-existing-code-9780134757711

### Coordinate by events, never timers
- Event Notification (Fowler, "What do you mean by 'Event-Driven'?"):
  https://martinfowler.com/articles/201701-event-driven.html
- Event-Driven Consumer (Hohpe and Woolf, Enterprise Integration Patterns):
  https://www.enterpriseintegrationpatterns.com/patterns/messaging/EventDrivenConsumer.html
- Polling Consumer (Hohpe and Woolf, Enterprise Integration Patterns):
  https://www.enterpriseintegrationpatterns.com/patterns/messaging/PollingConsumer.html
- Publish-Subscribe Channel (Hohpe and Woolf, Enterprise Integration Patterns):
  https://www.enterpriseintegrationpatterns.com/patterns/messaging/PublishSubscribeChannel.html

### One concept, one domain
- Bounded Context (Evans, Domain-Driven Design Reference):
  https://www.domainlanguage.com/wp-content/uploads/2016/05/DDD_Reference_2015-03.pdf
- Bounded Context (Fowler, bliki): https://martinfowler.com/bliki/BoundedContext.html
- Liveness versus readiness probes (Kubernetes docs):
  https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/

### A shared domain has one model
- Ubiquitous Language and Shared Kernel (Evans, Domain-Driven Design Reference):
  https://www.domainlanguage.com/wp-content/uploads/2016/05/DDD_Reference_2015-03.pdf
- Canonical Data Model (Hohpe and Woolf, Enterprise Integration Patterns):
  https://www.enterpriseintegrationpatterns.com/patterns/messaging/CanonicalDataModel.html

### Trace every invariant to the owner before encoding it
- Requirements Prerequisite (McConnell, Code Complete 2, 3.4 "Requirements Prerequisite"):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf

### Every persisted record carries audit fields
- Framework auditing (Spring Data JPA): https://docs.spring.io/spring-data/jpa/reference/auditing.html

### Persistence lives behind repositories
- Repository (Fowler, PoEAA): https://martinfowler.com/eaaCatalog/repository.html
- Data Mapper (Fowler, PoEAA): https://martinfowler.com/eaaCatalog/dataMapper.html
- Unit of Work (Fowler, PoEAA): https://martinfowler.com/eaaCatalog/unitOfWork.html
- Global Query Filters (EF Core): https://learn.microsoft.com/en-us/ef/core/querying/filters
- Layered Architecture (Evans, Domain-Driven Design Reference):
  https://www.domainlanguage.com/wp-content/uploads/2016/05/DDD_Reference_2015-03.pdf

### Concepts
- Ubiquitous Language and Intention-Revealing Interfaces (Evans, Domain-Driven Design
  Reference): https://www.domainlanguage.com/wp-content/uploads/2016/05/DDD_Reference_2015-03.pdf
- The Power of Variable Names (McConnell, Code Complete 2, ch. 11):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf

### Prior art first
- Look for Common Design Patterns (McConnell, Code Complete 2, ch. 5, 5.3):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf
- Choose Boring Technology (McKinley): https://mcfunley.com/choose-boring-technology
- Competing Consumers (Hohpe and Woolf, Enterprise Integration Patterns):
  https://www.enterpriseintegrationpatterns.com/patterns/messaging/CompetingConsumers.html
- Transactional outbox (Richardson):
  https://microservices.io/patterns/data/transactional-outbox.html

### Right-size
- Yagni (Fowler, bliki): https://martinfowler.com/bliki/Yagni.html
- Beck Design Rules (Fowler, bliki): https://martinfowler.com/bliki/BeckDesignRules.html
- Speculative Generality (Fowler, Refactoring, 2nd ed., ch. 3, table of contents):
  https://www.informit.com/store/refactoring-improving-the-design-of-existing-code-9780134757711

### State costs, don't sell
- Documenting Architecture Decisions (Nygard):
  https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions

### Goal-oriented
- Impact Mapping (Adzic): https://www.impactmapping.org/

### The spec is the source of truth
- Design by Contract (Meyer, "Applying 'Design by Contract'"):
  https://se.inf.ethz.ch/~meyer/publications/computer/contract.pdf

### No backwards compatibility
- Parallel Change, also called expand and contract (Sato, martinfowler.com): https://martinfowler.com/bliki/ParallelChange.html
- Semantic Versioning: https://semver.org/

### The Architects rule
- Iterate, under 5.4 "Design Practices" (McConnell, Code Complete 2, ch. 5):
  https://ptgmedia.pearsoncmg.com/images/9780735619678/samplepages/9780735619678a.pdf

### Consumer profiles
- Personas (Nielsen Norman Group, "Personas Make Users Memorable"):
  https://www.nngroup.com/articles/persona/

### Usable from the interface alone
- Cognitive walkthrough (Nielsen Norman Group): https://www.nngroup.com/articles/cognitive-walkthroughs/
- Readme Driven Development (Preston-Werner):
  https://tom.preston-werner.com/2010/08/23/readme-driven-development.html

### Easy to use right, hard to use wrong
- "Make interfaces easy to use correctly and hard to use incorrectly" (Meyers, IEEE Software,
  2004): https://www.aristeia.com/Papers/IEEE_Software_JulAug_2004_revised.htm
- The Pit of Success (Mariani, quoted by Abrams):
  https://learn.microsoft.com/archive/blogs/brada/a-reminder-as-we-start-detailed-design-and-implementation

### Composable
- Pipes and Filters (Hohpe and Woolf, Enterprise Integration Patterns):
  https://www.enterpriseintegrationpatterns.com/patterns/messaging/PipesAndFilters.html
- Closure of Operations (Evans, Domain-Driven Design Reference):
  https://www.domainlanguage.com/wp-content/uploads/2016/05/DDD_Reference_2015-03.pdf
- Orthogonality (Hunt and Thomas, The Pragmatic Programmer, table of contents):
  https://pragprog.com/titles/tpp20/the-pragmatic-programmer-20th-anniversary-edition/

### Speaks the domain's language
- Ubiquitous Language (Evans, Domain-Driven Design Reference):
  https://www.domainlanguage.com/wp-content/uploads/2016/05/DDD_Reference_2015-03.pdf
- Ubiquitous Language (Fowler, bliki): https://martinfowler.com/bliki/UbiquitousLanguage.html
- Match Between the System and the Real World, heuristic 2 (Nielsen):
  https://www.nngroup.com/articles/ten-usability-heuristics/

### Errors are part of the experience
- Help Users Recognize, Diagnose, and Recover from Errors, heuristic 9 (Nielsen):
  https://www.nngroup.com/articles/ten-usability-heuristics/
- Problem Details for HTTP APIs (RFC 9457): https://www.rfc-editor.org/rfc/rfc9457
