import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0935 (rejected): moving a civil servant one post up by transfer (KS Zakon o državnoj službi čl. 30 st. 3) and promotion by internal advertisement (čl. 43 st. 2)

Zakon o državnoj službi u Kantonu Sarajevo (ZDS; Službene novine Kantona Sarajevo 31/16, 45/19, 6/25, the amendments applied
in `corpus/`). Formalized in MH-891.

* Čl. 29: "Popuna upražnjenog radnog mjesta državnog službenika u organu državne službe vrši se na način utvrđen u čl. 30.
  do 34. ovog zakona za koji se, u zavisnosti od konkretne potrebe i situacije, odluči rukovodilac organa državne službe."
* Čl. 30 st. 3: "Premještaj se može izvršiti sa ili bez saglasnosti državnog službenika koji se premješta sa jednog radnog
  mjesta na drugo radno mjesto iste ili neposredno više, odnosno neposredno niže pozicije radnog mjesta koje je upražnjeno u
  organu državne službe, odnosno u drugom organu državne službe istog nivoa vlasti, a u okviru radnih mjesta propisanih u
  članu 10. stav (1) tač. b) do k) ovog zakona, ako postoji potreba službe, prema ocjeni rukovodioca organa državne službe."
* Čl. 43 st. 1: "Rukovodilac organa državne službe može vršiti unapređenje državnog službenika u organu kojim rukovodi na više
  radno mjesto, u okviru radnih mjesta iz člana 10. stav (1) tač. b) do k) ovog zakona, a vrši se kada postoji upražnjeno
  radno mjesto."
* Čl. 43 st. 2: "Unapređenje se vrši putem internog oglasa, koji traje najmanje deset dana od dana objavljivanja, …"

**The act's reading: two instruments.** Čl. 43 st. 2 says how an 'unapređenje' is made, not how every higher post is filled.
The act keeps 'premještaj' and 'unapređenje' apart: čl. 41 st. 6 names both side by side ("prilikom unapređenja i internih
premještaja"), each has its own decision (čl. 30 st. 4 "rješenje o premještaju", čl. 43 st. 5 "rješenje o unapređenju") and
its own limits (čl. 30 st. 3 service need, st. 6 once a year), and čl. 29 leaves the choice of a way of čl. 30 to 34 to the
head. Čl. 30 st. 3 names the immediately higher position in terms. So a transfer upwards honours čl. 43 st. 2, which asks an
advertisement of promotions, and the norms never collide (`not_genuine`).

**The other reading.** If every move to a higher vacant post of the body were an 'unapređenje', the two would collide
(`collide_if_every_rise_is_promotion`). But then the limb of čl. 30 st. 3 on the higher post in the same body, the only one
that meets čl. 43, covers a part of what čl. 43 covers (one step, with a service need, against any step with or without one)
and would have no application at all if čl. 43 st. 2 prevailed: it is the special rule (`settled_if_every_rise_is_promotion`).
The limbs on equal and lower posts and on other bodies are separate permissions that meet no duty of čl. 43. The positive
grade (čl. 42) is a requirement of a lawful promotion, not a condition for čl. 43 st. 2 to govern.
-/

namespace BihLaw.Findings.Bih0935

open BihLaw

/-- Where the vacant post stands against the civil servant's present one. -/
inductive Level where
  | lower | equal
  /-- higher by `extra + 1` steps; 0 is "neposredno više" -/
  | higher (extra : Nat)
  /-- lower by more than one step -/
  | farLower
  deriving DecidableEq

/-- A vacant post and a civil servant who might be moved to it. -/
structure Vacancy where
  level : Level
  /-- the post is in the body the civil servant works in -/
  sameBody : Bool
  /-- another body, of the same level of government -/
  sameGovernment : Bool
  /-- both posts are among those of čl. 10 st. 1 tač. b to k -/
  inRange : Bool

/-- The instrument by which the post is filled. -/
inductive Instrument where
  | transfer | promotion
  deriving DecidableEq

/-- What the head does. -/
structure Filling where
  instrument : Instrument
  /-- an internal advertisement of at least ten days was held on the notice board -/
  internalAd : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o državnoj službi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article }

/-- "ako postoji potreba službe, prema ocjeni rukovodioca organa državne službe". -/
def serviceNeed : OpenTerm Vacancy :=
  { term := "ako postoji potreba službe", source := src "čl. 30 st. 3",
    decidedBy := "the head of the civil service body",
    why := "the article leaves it to the head's assessment and gives no criteria" }

/-- Čl. 30 st. 3 (quoted above). Conditions encoded: the post is equal, or one step higher or lower; it is vacant in the body
or in another body of the same level of government; within the range of posts; there is a service need. Allowed: a
transfer, with or without an advertisement. -/
def mayTransfer : Norm Vacancy Filling :=
  { source := src "čl. 30 st. 3",
    scope := fun v => (v.level = .equal ∨ v.level = .higher 0 ∨ v.level = .lower) ∧
      (v.sameBody = true ∨ v.sameGovernment = true) ∧ v.inRange = true ∧ serviceNeed.Holds v,
    deontic := .permission fun _ f => f.instrument = .transfer }

/-- The conditions of čl. 43 st. 1: a higher vacant post in the body, within the range. -/
def rise (v : Vacancy) : Prop := (∃ n, v.level = .higher n) ∧ v.sameBody = true ∧ v.inRange = true

/-- Čl. 43 st. 2 with st. 1 (quoted above), on the act's reading. Compliant: a promotion is made through an internal
advertisement. -/
def promotionByAd : Norm Vacancy Filling :=
  { source := src "čl. 43 st. 2",
    scope := rise,
    deontic := .duty fun _ f => f.instrument = .promotion → f.internalAd = true }

/-- The two norms collide in no situation: what čl. 30 st. 3 allows is a transfer, and čl. 43 st. 2 asks an advertisement of
promotions. -/
theorem not_collide (v : Vacancy) : ¬ Collide mayTransfer promotionByAd v := by
  intro ⟨_, _, f, hp, hn⟩
  apply hn
  intro h
  have hp' : f.instrument = .transfer := hp
  rw [hp'] at h
  exact Instrument.noConfusion h

theorem not_genuine : ¬ GenuineConflict mayTransfer promotionByAd :=
  fun ⟨v, h⟩ => not_collide v h.1

/-- The other reading: every move to a higher vacant post of the body is a promotion and needs the advertisement. -/
def everyRiseByAd : Norm Vacancy Filling :=
  { promotionByAd with deontic := .duty fun _ f => f.internalAd = true }

/-- The limb of čl. 30 st. 3 that meets čl. 43: the immediately higher post in the same body. -/
def mayTransferUp : Norm Vacancy Filling :=
  { mayTransfer with
    scope := fun v => v.level = .higher 0 ∧ v.sameBody = true ∧ v.inRange = true ∧ serviceNeed.Holds v }

/-- On that reading they collide wherever the head finds a service need. -/
theorem collide_if_every_rise_is_promotion (v : Vacancy) (h : mayTransferUp.scope v) :
    Collide mayTransferUp everyRiseByAd v := by
  refine ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl ⟨⟨0, h.1⟩, h.2.1, h.2.2.1⟩, ⟨.transfer, false⟩, rfl, ?_⟩
  intro hc
  exact Bool.noConfusion hc

/-- And the transfer rule is the special one: every case of it is a case of čl. 43, and a post two steps up is not a case of
it. -/
theorem settled_if_every_rise_is_promotion : Settled mayTransferUp everyRiseByAd := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro v h
    exact ⟨⟨0, h.1⟩, h.2.1, h.2.2.1⟩
  · refine ⟨⟨.higher 1, true, true, true⟩, ⟨⟨1, rfl⟩, rfl, rfl⟩, ?_⟩
    intro h
    exact absurd h.1 (by decide)

theorem not_genuine_if_every_rise_is_promotion : ¬ GenuineConflict mayTransferUp everyRiseByAd :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_every_rise_is_promotion) h

end BihLaw.Findings.Bih0935
