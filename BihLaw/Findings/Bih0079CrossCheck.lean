import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0079, cross-check (MH-314)

Second formalization, written without reading `BihLaw.Findings.Bih0079` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/brcko/zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine/` (39/25, the law as adopted;
it has no amending act).

**The law.** Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 39/25), čl. 21 (Ponuda):

* st. 1: "Poslovni subjekti dostavljaju pismene ponude u roku određenom u obavještenju o namjeri
  davanja koncesije, …"
* st. 2: "Rok za dostavljanje ponude ne može biti kraći od 30 dana od dana objave obavještenja o
  namjeri davanja koncesije na zvaničnoj internet stranici Vlade."
* st. 4: "Ponuda je obavezujuća za ponuđača koji je dostavio ponudu, do isteka roka iz stava 2 ovog
  člana."
* st. 6: "U roku za dostavu ponude ponuđač može izmijeniti svoju ponudu, dopuniti je ili odustati od
  ponude, a nakon isteka roka za dostavljanje ponuda, ponuda se može samo pojašnjavati ili dopuniti na
  zahtjev Komisije."
* st. 7: "Na zahtjev davaoca koncesije, ponuđač može produžiti rok važenja svoje ponude."

**The collision.** The Government publishes a notice of intent to grant a concession with a
deadline for tenders of 30 days, the shortest st. 2 allows. A company submits its tender on day 10
and on day 20 withdraws it. St. 6 allows that ("u roku za dostavu ponude ponuđač može … odustati od
ponude"). St. 4 makes the tender binding on the tenderer who submitted it "do isteka roka iz stava 2",
so until day 30 the tenderer may not withdraw it. Same act, same situations, no priority clause:
genuine (`conflict`).

**Readings.**

* "rok iz stava 2" is the deadline for tenders that st. 2 governs (set in the notice, st. 1, at least
  30 days). Read as the bare 30-day minimum of st. 2, it is the same in the witness, whose deadline is
  30 days; so the collision does not depend on the reading.
* "obavezujuća za ponuđača" means at least that the tenderer cannot unilaterally withdraw the tender
  ("odustati"). Whether it also bars changes (st. 6 allows those too) is not needed.
* The two provisions cover the same period: st. 4 "do isteka roka", st. 6 "u roku za dostavu
  ponude"; both concern a tender already submitted (one cannot withdraw a tender not submitted).
  Equal scopes, so *lex specialis* does not decide; neither provision says it prevails.
* Most likely st. 4 meant the tender to bind from the deadline on, or until its validity expires
  (st. 7 speaks of the tender's "rok važenja"); as written, it binds exactly while st. 6 allows
  withdrawal, and stops binding when the procedure begins. That is the text's defect; the formal
  collision is the period both cover.
-/

namespace BihLaw.Findings.Bih0079CrossCheck

open BihLaw

/-- A tender in a concession procedure, on a given day. Days count from the publication of the
notice of intent on the Government's website. -/
structure Situation where
  /-- the deadline for tenders set in the notice (days after publication) -/
  deadline : Nat
  /-- the tenderer has submitted its tender -/
  submitted : Bool
  /-- the day in question -/
  day : Nat
  deriving Repr, DecidableEq

/-- What the tenderer does with its tender on that day. -/
structure Conduct where
  withdraws : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 39/25", article }

/-- čl. 21 st. 6. Condition: "U roku za dostavu ponude", the tender submitted. Permission: the
tenderer "može … odustati od ponude". -/
def mayWithdraw : Norm Situation Conduct :=
  { source := src "čl. 21 st. 6",
    scope := fun s => s.submitted = true ∧ s.day < s.deadline,
    deontic := .permission fun _ c => c.withdraws = true }

/-- čl. 21 st. 4 (with st. 2). Condition: a tender submitted ("ponuđača koji je dostavio ponudu"),
before the expiry of the deadline of st. 2. Duty: the tender "je obavezujuća za ponuđača", so it is
not withdrawn. -/
def binding : Norm Situation Conduct :=
  { source := src "čl. 21 st. 4",
    scope := fun s => s.submitted = true ∧ s.day < s.deadline,
    deontic := .duty fun _ c => c.withdraws = false }

/-- The witness: a 30-day deadline, the tender submitted, day 20. -/
def witness : Situation := { deadline := 30, submitted := true, day := 20 }

theorem collide : Collide mayWithdraw binding witness := by
  refine ⟨⟨⟨rfl, by decide⟩, fun e he => by cases he⟩, ⟨⟨rfl, by decide⟩, fun e he => by cases he⟩,
    ⟨true⟩, rfl, ?_⟩
  show ¬ (true = false)
  decide

theorem unsettled : ¬ Settled mayWithdraw binding ∧ ¬ Settled binding mayWithdraw :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A tender submitted on day 10 of a 30-day deadline and withdrawn on day 20: čl. 21 st. 6 allows
the withdrawal, čl. 21 st. 4 binds the tenderer to the tender until day 30. -/
theorem conflict : GenuineConflict mayWithdraw binding :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0079CrossCheck
