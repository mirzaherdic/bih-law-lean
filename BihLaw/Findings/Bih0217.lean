import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0217 (rejected): between entry into force and application: this law governs acquisitions of real rights from its entry into force (FBiH Zakon o stvarnim pravima čl. 359 st. 1) vs proceedings begun before its application end under the earlier regulations (čl. 372 as amended by 100/13; čl. 374)

Zakon o stvarnim pravima (Službene novine Federacije BiH 66/13, 100/13; čl. 359 and 374 as in 66/13, čl. 371 st. 1 and
čl. 372 as amended by 100/13). Formalized in MH-476.

čl. 359 (heading 'Primjena zakona') st. 1: 'Na sticanje, promjenu, pravne učinke i prestanak stvarnih prava od dana
stupanja na snagu ovoga zakona primjenjuju se odredbe ovoga zakona, ako posebnim zakonom nije drukčije određeno.' St. 2:
'Na sticanje, promjenu, pravne učinke i prestanak stvarnih prava do dana stupanja na snagu ovoga zakona primjenjuju se
propisi koji su važili u trenutku sticanja, promjene i prestanka prava i njihovih pravnih učinaka.'

čl. 372 (heading 'Započeti postupci'): 'Postupci o sticanju, zaštiti i prestanku prava vlasništva i drugih stvarnih prava
započeti na osnovu propisa koji su bili na snazi do dana početka primjene ovoga zakona okončat će se po odredbama tih
propisa.' čl. 374: '… stupa na snagu osmog dana od dana objavljivanja …, a počet će se primjenjivati šest mjeseci nakon
njegovog stupanja na snagu.' čl. 371 st. 1 (as amended): 'Početkom primjene ovoga zakona prestaju važiti sljedeći
zakoni: …'

Dates: published 28 August 2013, in force 5 September 2013, applied from 5 March 2014 (meta.json; čl. 374). 100/13
(18 December 2013) replaced 'dana stupanja na snagu' by 'dana početka primjene' in čl. 372 and moved the repeal of the
earlier laws (čl. 371 st. 1) to the start of application.

The decision. čl. 359 st. 1 and st. 2 are one intertemporal rule (one article, 'Primjena zakona'): every acquisition,
change and end of a real right is governed by this law if it happened from the entry into force, by the regulations
then valid if before. čl. 372 is the transitional rule for one class of those cases: those on which a proceeding was
begun before the start of application. It governs a strict part of the cases of čl. 359, in one act, rank and legal
order, and neither article has a clause on priority (the proviso of čl. 359 st. 1 yields to a special law, not to a
provision of this act): *lex specialis* settles the pair for čl. 372 (`settled`, `not_genuine`). The amendment points the
same way: had čl. 359 prevailed in pending proceedings, čl. 372 would agree with it only for facts before the entry into
force, which čl. 359 st. 2 already sends to the earlier regulations (`agrees_only_before_entry`), and be overridden for
every other case; the change 100/13 made to čl. 372 would have decided nothing. On the candidate's doubt (2), čl. 372
fixes only the procedure of pending cases; then the provisions do not meet at all. Either way the collision is no
defect.

Read paragraph by paragraph, čl. 359 st. 1 alone against čl. 372, the scopes cross and the collision would be genuine
(`literal_genuine`); that comparison cuts one rule in two.

Modelling choices.
* Situation: a case on the acquisition, change or end of a real right decided after 5 March 2014, when every provision
  of the act applies (no `BihLaw.Temporal` window is in question): whether the fact happened before the entry into
  force, between entry into force and application, or after; and whether a proceeding on it was begun before the start
  of application under the regulations then in force.
* Conduct: the body of rules the court decides the case by: this law or the earlier regulations. Whether the two give
  different outcomes is not shown (the earlier laws listed in čl. 371 st. 1 are not in `corpus/`); the rejection does
  not depend on it.
-/

namespace BihLaw.Findings.Bih0217

/-- When the fact (acquisition, change, end of the right) happened. -/
inductive When where
  /-- Before 5 September 2013, the entry into force. -/
  | beforeEntry
  /-- From 5 September 2013 to 4 March 2014: in force, not yet applied. -/
  | window
  /-- From 5 March 2014, the start of application. -/
  | afterApplication
  deriving Repr, DecidableEq

/-- A case on a real right decided after the start of application. -/
structure Case where
  factAt : When
  /-- A proceeding on the acquisition, protection or end of the right was begun before the start of application under
  the regulations then in force (čl. 372). -/
  begunBeforeApplication : Bool
  deriving Repr

/-- The body of rules the court decides by. -/
inductive Rules where
  | thisLaw
  | earlierRegulations
  deriving Repr, DecidableEq

def act : String := "Zakon o stvarnim pravima"

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act, gazette := "Službene novine Federacije BiH 66/13, 100/13", article }

/-- The rules čl. 359 st. 1 and 2 assign by the date of the fact. -/
def byDate : When → Rules
  | .beforeEntry => .earlierRegulations
  | _ => .thisLaw

/-- čl. 359 st. 1 and st. 2, one rule: "Na sticanje, promjenu, pravne učinke i prestanak stvarnih prava od dana stupanja
na snagu ovoga zakona primjenjuju se odredbe ovoga zakona, ako posebnim zakonom nije drukčije određeno." / "… do dana
stupanja na snagu ovoga zakona primjenjuju se propisi koji su važili u trenutku sticanja, promjene i prestanka prava …"

Conditions encoded: every acquisition, change or end of a real right (no special law provides otherwise; none is in
question). Compliant: deciding by this law for facts from the entry into force, by the earlier regulations before. -/
def art359 : Norm Case Rules :=
  { source := src "čl. 359 st. 1, st. 2"
    scope := fun _ => True
    deontic := .duty fun k r => r = byDate k.factAt }

/-- čl. 372 (as amended by 100/13): "Postupci o sticanju, zaštiti i prestanku prava vlasništva i drugih stvarnih prava
započeti na osnovu propisa koji su bili na snazi do dana početka primjene ovoga zakona okončat će se po odredbama tih
propisa."

Condition encoded: a proceeding on the right begun before the start of application. Compliant: finishing it by the
earlier regulations. -/
def art372 : Norm Case Rules :=
  { source := src "čl. 372"
    scope := fun k => k.begunBeforeApplication = true
    deontic := .duty fun _ r => r = .earlierRegulations }

/-- Witness: in January 2014 a co-owner sells his share of a house to a stranger without offering it to the other
co-owner; in February 2014 the other co-owner sues; the court decides in 2015. -/
def witness : Case := { factAt := .window, begunBeforeApplication := true }

theorem collide : Collide art372 art359 witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun r ⟨h1, h2⟩ => by subst h1; exact Rules.noConfusion h2⟩

/-- An acquisition with no proceeding begun before the start of application falls under čl. 359 and not čl. 372. -/
def noPendingProceeding : Case := { witness with begunBeforeApplication := false }

theorem art372_moreSpecific : MoreSpecific art372 art359 :=
  ⟨fun _ _ => trivial, ⟨noPendingProceeding, trivial, fun h => Bool.noConfusion h⟩⟩

/-- *Lex specialis* settles the pair: čl. 372, the rule for proceedings begun before the start of application, governs a
strict part of the cases of čl. 359 in the same act, and neither has a clause on priority among the act's provisions.
The rejection names this theorem. -/
theorem settled : Settled art372 art359 :=
  settled_specialis_within_act rfl rfl rfl art372_moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the collision is not genuine, in the witness or anywhere. -/
theorem not_genuine : ∀ k, ¬ GenuineConflictAt art372 art359 k :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-- Within the cases of čl. 372, čl. 359 also sends the court to the earlier regulations exactly when the fact happened
before the entry into force: had čl. 359 prevailed, čl. 372 as amended by 100/13 would decide nothing čl. 359 st. 2
does not already decide. -/
theorem agrees_only_before_entry (k : Case) :
    byDate k.factAt = .earlierRegulations ↔ k.factAt = .beforeEntry := by
  cases h : k.factAt <;> simp [byDate]

/-! ### The paragraph-by-paragraph comparison -/

/-- čl. 359 st. 1 read as a rule of its own: facts from the entry into force are decided by this law. -/
def art359st1 : Norm Case Rules :=
  { source := src "čl. 359 st. 1"
    scope := fun k => k.factAt ≠ .beforeEntry
    deontic := .duty fun _ r => r = .thisLaw }

/-- A proceeding begun before the entry into force on a fact before it: čl. 372 only. -/
def oldCase : Case := { factAt := .beforeEntry, begunBeforeApplication := true }

/-- Read paragraph by paragraph the scopes cross and the collision would be genuine; the rejection rests on reading
čl. 359 st. 1 and 2 as the one rule they are. -/
theorem literal_genuine : GenuineConflict art372 art359st1 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => When.noConfusion h),
      fun r ⟨h1, h2⟩ => by subst h1; exact Rules.noConfusion h2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := oldCase) rfl (fun h => h rfl))
      (not_moreSpecific_of (t := noPendingProceeding) (fun h => When.noConfusion h) (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0217
