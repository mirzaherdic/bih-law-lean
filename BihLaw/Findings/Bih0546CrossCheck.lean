import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0546, cross-check (MH-626)

Second formalization, written without reading `BihLaw.Findings.Bih0546` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-626 and the text in
`corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju/` (the official consolidated text 8/25
with the amending law 8/26 applied by the project; 8/26 does not touch čl. 71a; see its `meta.json`).

**The texts** (Zakon o prostornom uređenju i građenju, Službeni glasnik Unsko-sanskog kantona 8/25 –
prečišćeni tekst, 8/26), čl. 71a "Stranke u postupku izdavanja urbanističke saglasnosti":

* st. 2: "Briše se." (deleted by the amending law 3/16; the consolidation 8/25 kept the number).
* st. 3: "Strankom u postupku smatra se i Općina, odnosno Kanton ako ispunjava neki od uslova iz prethodnog
  stava." (the only paragraph of čl. 71a that makes anyone a party).
* st. 4: "Nadležni organ kod kojeg se vodi postupak izdavanja urbanističke saglasnosti dužan je stranke u
  postupku pozvati na uvid u idejni projekat javnim pozivom, koji sadrži mjesto i vrijeme uvida u projekat,
  naziv investitora, te vrstu i lokaciju građevine."
* st. 6: "Izuzetno, ukoliko u postupku sudjeluje više od 10 stranaka iz stava (2) ovog člana, organ kod
  kojeg se vodi postupak izdavanja urbanističke saglasnosti poziva stranke radi uvida u idejni projekat
  putem javnog poziva."

**The rule.** st. 6's condition: more than ten parties take part in the procedure that are parties "iz
stava (2) ovog člana", i.e. persons whom st. 2 makes parties. The situation type is a procedure with the
list of its parties, each with the provision that makes it a party (`Basis`): st. 3 (the Municipality or
the Canton), or any provision outside čl. 71a (another act, the general rules of administrative procedure).
`Basis.paragraph` gives the paragraph of čl. 71a that is the basis; st. 2 is the basis of no party, because
its whole text is "Briše se." and it names no person or class of persons. So the number of parties "iz
stava (2)" is 0 in every procedure, never more than 10 (`defect`).

**Readings.**

* *'stranke iz stava (2)' are the parties st. 2 makes parties*, as the act itself uses "iz stava (N)" for
  what that paragraph provides (st. 7 "u roku iz stava (5) ovog člana", the time st. 5 fixes; čl. 64 st. 9
  "u roku iz stava (8) ovog člana"). st. 5 ("pojedinačnim pozivima strankama iz stava (2)") has the same
  gap and is not a condition of st. 6. The
  Municipality and the Canton are parties (if at all) "iz stava (3)"; even if they were counted with st. 2's
  class ("smatra se **i**"), they are two, never more than ten, and st. 3 is itself dead (BIH-0545).
* *A purposive reading* ("stranke iz stava (2)" as all parties to the procedure, the class st. 2 named
  before 3/16) is not the text; on it the rule would be live (`repaired_live`). The defect rests on the
  words as they stand.
* *The rule's effect* (a public call) is modelled as the authority's duty to invite by public call;
  `DeadRule` concerns the condition only. That st. 4 already requires a public call in every procedure does
  not bear on whether st. 6's condition can hold.
-/

namespace BihLaw.Findings.Bih0546CrossCheck

open BihLaw

/-- The provision that makes a person a party to the urban-planning-consent procedure. -/
inductive Basis where
  /-- čl. 71a st. 3: "Strankom u postupku smatra se i Općina, odnosno Kanton …" -/
  | st3
  /-- any provision outside čl. 71a -/
  | outside
  deriving DecidableEq, Repr

/-- The paragraph of čl. 71a that is the basis; `none` for a basis outside the article. st. 2 ("Briše
se.") makes no one a party, so it is no party's basis. -/
def Basis.paragraph : Basis → Option Nat
  | .st3 => some 3
  | .outside => none

structure Party where
  basis : Basis
  deriving DecidableEq, Repr

/-- An urban-planning-consent procedure and the parties taking part in it. -/
structure Procedure where
  parties : List Party
  deriving DecidableEq, Repr

/-- The number of parties taking part that are parties "iz stava (2)". -/
def fromSt2 (p : Procedure) : Nat :=
  (p.parties.filter fun x => x.basis.paragraph == some 2).length

/-- How the authority invites the parties to inspect the conceptual design. -/
structure Invitation where
  publicCall : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 71a st. 6: "Izuzetno, ukoliko u postupku sudjeluje više od 10 stranaka iz stava (2) ovog člana,
organ … poziva stranke radi uvida u idejni projekat putem javnog poziva." Condition: more than ten parties
"iz stava (2)" take part. -/
def publicCallSt6 : Norm Procedure Invitation :=
  { source := src "čl. 71a st. 6"
    scope := fun p => fromSt2 p > 10
    deontic := .duty fun _ i => i.publicCall = true }

theorem fromSt2_zero (p : Procedure) : fromSt2 p = 0 := by
  unfold fromSt2
  induction p.parties with
  | nil => rfl
  | cons x xs ih =>
    cases x with
    | mk b => cases b <;> simpa [List.filter, Basis.paragraph] using ih

/-- st. 2 is no party's basis, so no procedure has a party "iz stava (2)", let alone more than ten: the
condition of st. 6 never holds. -/
theorem defect : DeadRule publicCallSt6 := by
  intro p h
  have := fromSt2_zero p
  simp only [publicCallSt6] at h
  omega

/-- Control: read as "more than ten parties to the procedure" (the purposive reading), the rule is live,
e.g. with eleven parties under provisions outside čl. 71a. -/
def publicCallRepaired : Norm Procedure Invitation :=
  { publicCallSt6 with scope := fun p => p.parties.length > 10 }

theorem repaired_live : ¬ DeadRule publicCallRepaired :=
  not_deadRule_of_scope (s := ⟨List.replicate 11 ⟨.outside⟩⟩) (by simp [publicCallRepaired])

end BihLaw.Findings.Bih0546CrossCheck
