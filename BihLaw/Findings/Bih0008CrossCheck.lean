import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0008, cross-check (MH-266)

Second formalization, written without reading `BihLaw.Findings.Bih0008` or the finding's
explanation (docs/method.md, "Cross-check").

Zakon o upravnom postupku of the Federation of BiH (Službene novine Federacije BiH 2/98, 48/99,
61/22; the consolidated text in the corpus, which 61/22 did not change here), čl. 283,
execution of a non-monetary obligation by coercion (izvršenje prisilom):

* st. 1: where the obligor must allow or suffer something and acts against it, or must perform an
  act no one else can perform in his place, "organ koji provodi izvršenje prisilit će izvršenika na
  ispunjavanje obaveze izricanjem novčanih kazni". The coercive means of this article are fines.
* st. 2: the organ first threatens a coercive means for the case that the obligation is not met in
  the time left; if the obligor acts against the obligation in that time or the time passes in
  vain, "zapriječeno prisilno sredstvo će se odmah izvršiti, a ujedno će se odrediti novi rok za
  izvršenje radnje i zaprijetiti novom, strožijom prisilnom mjerom" ('zapriječeno' as published).
  So each fine after the first is the measure threatened when the previous one was executed, and
  it had to be stricter than that one; when its own time passes in vain it is executed as
  threatened.
* st. 3: "Prisilna novčana kazna koja se na osnovu stava 2. ovog člana izriče prvi put ne može biti
  veća od 50 DM." and, on the next line of the source, "Svaka kasnija prisilna novčana kazna može
  biti ponovo izrečena u istom iznosu." (The 1998 text still names DM; only the number matters
  here.)

Read literally, st. 3 sentence 2 allows a later fine in the same amount as the one before, which
st. 2 forbids: the later fine is the "new, stricter" measure. That is a permission conflict
(`conflict`). A second reading of 'u istom iznosu', 'up to the same amount' (the cap of 50 applies
to later fines too), turns st. 3 into a duty, and the pair still collides once a fine of 50 has
been imposed: no later fine can be both above 50 (st. 2) and at most 50 (`conflict_cap_reading`).

čl. 284 (immediate coercion where fines cannot carry out execution "ukoliko propisima nije
drugačije određeno") adds another means ("može provesti i neposrednom prisilom"); it says nothing
about the amount of a fine that is imposed, so it is not an exception to either paragraph.
-/

namespace BihLaw.Findings.Bih0008CrossCheck

open BihLaw

/-- The moment a later coercive fine is imposed in an execution under čl. 283, conducted by a body
bound by the act (čl. 1: the administrative bodies of the Federation and the cantons, city and
municipal administrations and other bodies deciding administrative matters, st. 1, and institutions
with public authority, st. 3).

* `mustTolerateAndActsAgainst`: the obligor must allow or suffer something and acts against that
  obligation (st. 1, first case).
* `nonSubstitutableAct`: the subject of execution is an act of the obligor that another person
  cannot perform in his place (st. 1, second case).
* `finesImposed`: how many fines have already been imposed under st. 2 in this execution.
* `lastFine`: the amount (DM in the text) of the last of them.
* `timeLapsed`: the new time set when the last fine was executed passed in vain, or the obligor
  acted against the obligation in it (st. 2 sentence 2), so the measure then threatened is executed
  now. -/
structure Stage where
  mustTolerateAndActsAgainst : Bool
  nonSubstitutableAct : Bool
  finesImposed : Nat
  lastFine : Nat
  timeLapsed : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The conditions both paragraphs share. St. 1: "Ako je izvršenik dužan da nešto dopusti ili da
trpi, pa postupa protivno toj obavezi, ili ako je predmet izvršenja izvršenikova radnja koju ne može
umjesto njega da izvrši druga osoba". St. 3: a fine imposed "na osnovu stava 2." after the first
one ("Svaka kasnija"): at least one fine was imposed before. St. 2: "ako ostavljeni rok
bezuspješno proteče" (or the obligor acts against the obligation in it), the threatened measure
"će se odmah izvršiti": that is when the later fine is imposed. -/
def Scope (s : Stage) : Prop :=
  (s.mustTolerateAndActsAgainst = true ∨ s.nonSubstitutableAct = true) ∧
    1 ≤ s.finesImposed ∧ s.timeLapsed = true

/-- čl. 283 st. 2: "… zapriječeno prisilno sredstvo će se odmah izvršiti, a ujedno će se odrediti
novi rok za izvršenje radnje i zaprijetiti novom, strožijom prisilnom mjerom." The fine imposed now
is the measure threatened when the last fine was executed: it must be stricter, i.e. higher, than
the last fine (st. 1: the measures are fines). The conduct is the amount of the fine imposed now. -/
def stricter : Norm Stage Nat :=
  { source := src "čl. 283 st. 2", scope := Scope,
    deontic := .duty fun s c => s.lastFine < c }

/-- čl. 283 st. 3 sentence 2: "Svaka kasnija prisilna novčana kazna može biti ponovo izrečena u
istom iznosu." Read literally: a later fine may be imposed in the same amount as the one
before. -/
def sameAmount : Norm Stage Nat :=
  { source := src "čl. 283 st. 3", scope := Scope,
    deontic := .permission fun s c => c = s.lastFine }

/-- čl. 283 st. 3, the other reading of 'u istom iznosu': a later fine may again be imposed up to
the same amount as the first, i.e. at most 50 ("ne može biti veća od 50 DM"). -/
def capReading : Norm Stage Nat :=
  { source := src "čl. 283 st. 3", scope := Scope,
    deontic := .duty fun _ c => c ≤ 50 }

/-- Under the literal reading the two paragraphs collide whenever a later fine is imposed: the
same amount is allowed by st. 3 and not stricter under st. 2. -/
theorem collide_of_scope (s : Stage) (h : Scope s) : Collide sameAmount stricter s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    s.lastFine, rfl, Nat.lt_irrefl _⟩

/-- The witness: the obligor must perform an act only he can perform; a first fine of 50 DM was
threatened and imposed, and with it a new time set and a stricter measure threatened; that time
passed in vain, so the second fine is imposed now. -/
def witness : Stage :=
  { mustTolerateAndActsAgainst := false, nonSubstitutableAct := true, finesImposed := 1,
    lastFine := 50, timeLapsed := true }

/-- In the witness, st. 3 allows the second fine to be imposed again at 50, while st. 2 makes
it the "new, stricter" measure, which 50 is not. Both paragraphs are in one article of one act
with the same conditions and neither gives way to the other, so no priority rule settles the
collision. -/
theorem conflict : GenuineConflict sameAmount stricter :=
  ⟨witness, collide_of_scope witness ⟨.inr rfl, by decide, rfl⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Under the cap reading the paragraphs collide once a fine of 50 has been imposed: the next
fine must exceed 50 (st. 2) and may not (st. 3). -/
theorem conflict_cap_reading : GenuineConflict stricter capReading :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.inr rfl, by decide, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨.inr rfl, by decide, rfl⟩,
      fun c h => by
        have h₁ : 50 < c := h.1
        have h₂ : c ≤ 50 := h.2
        omega⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0008CrossCheck
