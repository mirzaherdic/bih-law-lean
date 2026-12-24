import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0790, cross-check (MH-1137)

Second formalization, written without reading `BihLaw.Findings.Bih0790` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1137 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju/`.

**The texts.**

* Framework law čl. 18 st. 1, 3: "Rektora javnog univerziteta bira senat na osnovu javnog konkursa.", "Direktora javne
  visoke škole bira senat na osnovu javnog konkursa."; st. 5: "Rektor, odnosno direktor bira se na mandat od četiri
  godine i može biti ponovo izabran."
* Cantonal law čl. 52 st. 1: "Rektora sveučilišta i ravnatelja visoke škole bira senat na temelju javnog natječaja, na
  mandat od četiri godine, i mogu biti ponovo izabrani još jedanput."
* Framework law čl. 63 st. 1 (cantonal laws are to be brought into line with it) and st. 2 (the cantons regulate
  "sva pitanja … koja nisu regulirana ovim zakonom").

**Readings.**

* St. 5 says of any rector or director in office that they may be elected again, and sets no number. After the
  second mandate they are still a rector whom st. 5 lets be elected again. Re-election is therefore regulated by
  the framework law, not a question st. 2 of čl. 63 leaves to the canton.
* 'Još jedanput' allows one re-election: whoever has had two mandates may not be elected. Whether it counts all
  mandates or only consecutive ones is left open by the text; `mandates` counts consecutive mandates at the same
  institution, which are barred on either reading.
* Čl. 18 speaks in st. 1 and 3 of public institutions; st. 5 is read within them (the narrower reading).
* Theological institutions are outside both laws (čl. 65; čl. 160). Čl. 15 st. 5 of the cantonal law lets several
  founders of a public institution agree which laws apply to it: an exception of the cantonal norm.
-/

namespace BihLaw.Findings.Bih0790CrossCheck

open BihLaw

/-- A person standing for election as head of a higher education institution. -/
structure Candidacy where
  /-- "javnog univerziteta", "javne visoke škole" -/
  publicInstitution : Bool
  theological : Bool
  /-- the institution works in the canton, or the canton is its founder or co-founder (cantonal čl. 1, čl. 2 st. 1) -/
  underCantonalLaw : Bool
  /-- the co-founders agreed that another law applies (cantonal čl. 15 st. 5) -/
  foundersChoseOtherLaw : Bool
  /-- the candidate meets the conditions of the office and the senate elects on a public competition
  (framework čl. 18 st. 1–4, cantonal čl. 51 and 52) -/
  eligibleOnCompetition : Bool
  /-- consecutive four-year mandates already held in the office at the institution -/
  mandates : Nat
  deriving DecidableEq, Repr

/-- What the senate does. -/
inductive Senate where
  | elects
  | doesNotElect
  deriving DecidableEq, Repr

/-- Framework law čl. 18 st. 5: "Rektor, odnosno direktor … može biti ponovo izabran" (someone who has held the
office). -/
def reelection : Norm Candidacy Senate where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 18 st. 5" }
  enacted := 20070815
  scope := fun s => s.publicInstitution = true ∧ s.theological = false ∧ s.eligibleOnCompetition = true ∧
    1 ≤ s.mandates
  deontic := .permission fun _ c => c = .elects

/-- Cantonal law čl. 15 st. 5: "osnivači (suosnivači) mogu sporazumom odrediti koji će se zakonski propisi
primjenjivati na tu visokoškolsku ustanovu". -/
def otherLawAgreed : Exception Candidacy where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 15 st. 5" }
  holds := fun s => s.publicInstitution = true ∧ s.foundersChoseOtherLaw = true

/-- Cantonal law čl. 52 st. 1: "mogu biti ponovo izabrani još jedanput". A person who has had the first mandate and
the one re-election may not be elected. Public and private institutions alike. -/
def onceMore : Norm Candidacy Senate where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article := "čl. 52 st. 1" }
  enacted := 20090714
  scope := fun s => s.underCantonalLaw = true ∧ s.theological = false
  exceptions := [otherLawAgreed]
  deontic := .duty fun s c => 2 ≤ s.mandates → c = .doesNotElect

/-- A rector of a public university who has completed two mandates and stands again. -/
def witness : Candidacy :=
  { publicInstitution := true, theological := false, underCantonalLaw := true, foundersChoseOtherLaw := false
    eligibleOnCompetition := true, mandates := 2 }

/-- The rector of a public university in the canton, elected twice for four years, applies to the new competition and
meets every condition. The framework law says a rector may be elected again; the cantonal law bars a second
re-election. Two legal orders, no clause giving way: nothing reconciles them. -/
theorem conflict : GenuineConflict reelection onceMore := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by simp [reelection, onceMore])
    (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [reelection, witness])
  · exact ⟨by simp [onceMore, witness], by simp [onceMore, otherLawAgreed, witness]⟩
  · exact ⟨.elects, rfl, fun h => by cases h (by decide)⟩

/-- Control: the first re-election collides with nothing. -/
theorem first_reelection_ok (s : Candidacy) (h : s.mandates = 1) : ¬ Collide reelection onceMore s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun h2 => by omega

end BihLaw.Findings.Bih0790CrossCheck
