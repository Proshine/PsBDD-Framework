# PsBDD: Preserving Intent in Long-Lived Delphi Applications
## A Practical Workflow and Reference Architecture for Solo Delphi Developers

---

# Slide 1
## PsBDD
### Preserving Intent in Long-Lived Delphi Applications

#### Slide Content

A Practical Workflow and Reference Architecture for Solo Delphi Developers

#### Speaker Notes

This presentation is not primarily about testing, MVVM, or Spring4D.

It is about a problem I encountered while maintaining Delphi applications over many years.

As my applications became more decoupled, more maintainable, and more testable, they also became increasingly difficult to understand after spending time away from them.

PsBDD grew from a desire to preserve intent.

Many of these ideas were influenced by early Delphi MVVM concepts, later reinforced by quality-driven development practices, and ultimately shaped by the experience of maintaining real software over long periods of time.

The audience for PsBDD is often not another developer.

It is frequently future-me.

---

# Slide 2
## The Problem

#### Slide Content

Software outlives memory.

Questions after six months:

- Why does this feature exist?
- What was I building?
- What's finished?
- What comes next?

#### Speaker Notes

Most software discussions focus on implementation.

The problem I repeatedly encountered was understanding.

Returning after six months, I could still read the code.

The architecture still existed.

The application still ran.

What I had lost was context.

Why did I build this?

What business problem was I solving?

What remains unfinished?

The larger the application became, the more significant this problem became.

---

# Slide 3
## Why This Matters

#### Slide Content

Good architecture creates:

✅ Flexibility

✅ Reuse

✅ Testability

But also:

❌ Reduced Visibility

❌ Harder Onboarding

❌ Lost Intent

#### Speaker Notes

This is the paradox of good architecture.

As systems become:

- More decoupled
- More reusable
- More testable

they also become harder to mentally reconstruct.

A poorly designed form may be ugly, but all the behavior is visible in one place.

A well-designed architecture distributes behavior intentionally.

Understanding eventually becomes the bottleneck.

---

# Slide 4
## The Four PsBDD Pillars

#### Slide Content

Focus

Roadmap

Documentation

Verification

#### Speaker Notes

These pillars emerged gradually.

Focus prevents me from wandering between ideas.

Roadmap records where I am and where I intend to go.

Documentation preserves intent.

Verification ensures behavior remains correct.

Testing supports all four pillars, but it is not the primary goal.

---

# Slide 5
## Traditional Solo Development

#### Slide Content

Idea

↓

Code

↓

Features

↓

Refactor

↓

More Ideas

↓

Lost Direction

#### Speaker Notes

Most solo developers have experienced this cycle.

An idea becomes code.

New ideas appear before the first idea is complete.

Requirements evolve.

Direction changes.

Eventually the project becomes a collection of partially connected ideas.

The challenge isn't writing code.

The challenge is maintaining focus.

---

# Slide 6
## The PsBDD Workflow

#### Slide Content

Feature

↓

Scenario

↓

Step Methods

↓

Implementation

↓

Generated Documentation

#### Speaker Notes

This is the central idea behind PsBDD.

A Feature identifies capability.

A Scenario describes behavior.

Step Methods describe workflow.

Implementation fulfills behavior.

Documentation becomes a byproduct rather than a separate activity.

One artifact is serving many purposes.

---

# Slide 7
## ClearView Service Manager

#### Slide Content

Window Cleaning

Gutter Cleaning

Pressure Washing

Customers

Scheduling

Appointments

Billing

#### Speaker Notes

The architecture is demonstrated using a fictional application.

I intentionally wanted a business domain that anyone could understand within seconds.

The business itself is not important.

The goal is to discuss behavior, workflow, architecture, and documentation.

---

# Slide 8
## One Scenario, Four Roles

#### Slide Content

Scenario:

Schedule Next Quarterly Service

Acts As:

- Requirement
- Roadmap
- Documentation
- Verification

#### Speaker Notes

A single scenario serves multiple purposes.

Before implementation it acts as a requirement.

During development it acts as a roadmap item.

After implementation it acts as documentation.

When executed it acts as verification.

Rather than maintaining four artifacts, we maintain one.

---

# Slide 9
## Application Shell Architecture

#### Slide Content

Main Form

↓

Main ViewModel

↓

Current Context

#### Speaker Notes

The Main Form acts primarily as an application shell.

It hosts a content panel.

The Main ViewModel becomes responsible for:

- Navigation
- Context replacement
- Context lifetime management

This keeps navigation concerns centralized.

---

# Slide 10
## Context Navigation

#### Slide Content

Context

↓

Application Bus

↓

Main ViewModel

↓

Spring4D Container

↓

New Context

#### Speaker Notes

Contexts generally do not create other contexts.

Instead they publish intent.

For example:

"Show Customer Details"

The Main ViewModel receives the request and performs composition.

This keeps navigation logic centralized.

---

# Slide 11
## Context Composition

#### Slide Content

Customer Context

├─ Search View

├─ Detail View

└─ History View

#### Speaker Notes

Contexts are simply views composed from smaller views.

There is no special hierarchy.

Each view remains reusable.

Composition is preferred over inheritance.

Large functionality emerges from small cooperating views.

---

# Slide 12
## Communication Rules

#### Slide Content

Commands

View → ViewModel → Model

Notifications

Model → IEvent → ViewModel

Broadcasts

Publisher → Bus → Subscribers

#### Speaker Notes

Different communication mechanisms solve different problems.

Commands use interfaces.

Notifications use Spring4D IEvent.

Application-wide communication uses the bus.

Each mechanism is used where it fits best.

Avoiding a one-size-fits-all solution keeps communication understandable.

---

# Slide 13
## Dataset-Centric MVVM

#### Slide Content

View

↓

ViewModel

↓

TDataSet

↓

Model

#### Speaker Notes

This architecture intentionally embraces Delphi's strengths.

The dataset becomes the binding contract between Model and ViewModel.

Persistence remains hidden below the model layer.

The source could be:

- SQL
- REST
- Files
- Memory Tables

The ViewModel does not care.

---

# Slide 14
## Business Rules and Services

#### Slide Content

Rules

- Scheduling
- Billing
- Validation

Services

- Confirmation
- File Dialog
- Input
- Clock

#### Speaker Notes

Business rules are extracted into reusable components.

Examples include:

- Scheduling calculations
- Validation
- Billing decisions

User interaction becomes a dependency represented by services.

PsBDD pushed the architecture toward this style because executable workflows eventually require user interaction to be abstracted.

---

# Slide 15
## Delphi Lifetime Management

#### Slide Content

Owner-Based Components

+

Interface References

↓

Cleanup()

#### Speaker Notes

This is one of the most Delphi-specific aspects of the architecture.

Delphi combines:

- Component ownership
- Interface reference counting

Both lifetime systems must be managed.

ViewModels implement Cleanup() to:

- Disconnect datasets
- Release interfaces
- Remove event subscriptions

Cleanup is not a workaround.

It is part of the architecture.

---

# Slide 16
## The Cost of Decoupling

#### Slide Content

Views

ViewModels

Models

Rules

Services

Events

Contexts

#### Speaker Notes

This is the most important slide in the presentation.

The architecture is not free.

We gain:

- Flexibility
- Reuse
- Testability

But we pay with complexity of understanding.

PsBDD exists largely because of this cost.

---

# Slide 17
## Progressive Disclosure

#### Slide Content

Feature

↓

Scenario

↓

Step Method

↓

Workflow

↓

Implementation

#### Speaker Notes

This slide captures the philosophy better than any other.

Developers should not begin with code.

They should begin with intent.

Feature.

Scenario.

Step Method.

Workflow.

Implementation.

Understanding occurs in layers.

Developers stop when they have enough understanding.

Not every investigation requires reaching implementation.

---

# Slide 18
## Future-Self Onboarding

#### Slide Content

Feature

↓

Scenario

↓

Step Methods

↓

Architecture

↓

Code

#### Speaker Notes

This is the success metric.

A developer should be able to clone the repository and understand:

- What the application does
- Why it exists
- What is complete
- What remains unfinished
- Where to begin

without contacting the original author.

The onboarding path begins with intent rather than implementation.

---

# Final Closing Statement

Decoupling improves software.

Decoupling also hides intent.

PsBDD attempts to make intent visible again through executable behavior.

The goal is not to generate tests.

The goal is not to create documentation.

The goal is to preserve understanding.

Everything else follows from that.