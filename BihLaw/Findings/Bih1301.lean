import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1301: the appeal against a decision of the Stegovno vijeće: to the Povjerenstvo za prizive (ŽZH Zakon o državnim službenicima čl. 62 st. 4) and decided by the Odbor za prizive (čl. 74 st. 1)

Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13; amendments applied in `corpus/`). Formalized in MH-989.

* Čl. 62 st. 4 (as 8/13 replaced it): 'Protiv odluke rukovoditelja tijela državne službe za laku povredu službene dužnosti i protiv
  odluke Stegovnog vijeća za tešku povredu službene dužnosti, državni službenik ima pravo podnijeti priziv Povjerenstvu za prizive
  državne službe Županije u roku od 15 dana od dana prijema odluke.'
* Čl. 74 st. 1: 'Odbor za prizive … odlučuje u drugom stupnju o svim prizivima koje se izjave na rješenja rukovoditelja tijela državne
  službe, i o prizivima koji se izjave na odluke stegovnog povjerenstva, kao i prizivima koje se izjave na odluke ravnatelja Agencije'.
* Čl. 84 st. 5: 'Do uspostavljanja i početka rada Odbora za prizive, poslove iz nadležnosti Odbora obavljat će Povjerenstvo za prizive
  državne službe Županije.' St. 6: it is 'privremeno radno tijelo Vlade Županije'.

**Which decisions.** Čl. 74 st. 1 names appeals against decisions of the disciplinary body as a group of their own. 'Stegovno
povjerenstvo' is the older name of the body 8/13 calls Stegovno vijeće (čl. 62 st. 3, 62a); no other disciplinary body is in the act.
For these decisions both provisions have the same conditions, so neither is special (`conflict`).
For a light breach čl. 74 st. 1 has only its general words on all decisions of the head; čl. 62 st. 4 is narrower there and prevails
(`light_settled`). The finding is therefore limited to decisions of the Stegovno vijeće.

**When.** Only once the Odbor has been set up and works. Before that čl. 84 st. 5 takes the case out of čl. 74 (an exception here), and
nothing collides (`no_collision_before`). Whether the Odbor was set up is not checked.

**The reading.** 'Povjerenstvo' in čl. 62 st. 4 is the body of čl. 84 st. 5, whose full name it has (`Reading.named`). For it: the
same amending law 8/13 wrote 'Odboru za prizive' in čl. 33 st. 5 and the Povjerenstvo here, so it used the two names side by side.
The other reading (`Reading.standIn`): the name means whichever body then does the Odbor's work, since the Povjerenstvo has no task but to
stand in for it. Then the appeal goes to the Odbor and nothing collides (`no_collision_if_standIn`). The cross-check has to weigh this.
-/

namespace BihLaw.Findings.Bih1301

open BihLaw

/-- First-instance decisions an appeal can be lodged against (čl. 62 st. 4, 74 st. 1). -/
inductive Decision where
  /-- of the head of the body, for a light breach -/
  | headLightBreach
  /-- of the head of the body, on another matter -/
  | headOther
  /-- of the Stegovno vijeće (čl. 74: 'stegovno povjerenstvo'), for a serious breach -/
  | disciplinaryCouncil
  /-- of the director of the Agency -/
  | agencyDirector
  deriving DecidableEq

/-- A civil servant's appeal. -/
structure Appeal where
  decision : Decision
  /-- days from receipt of the decision to the appeal -/
  days : Nat
  /-- the Odbor za prizive has been set up and works (čl. 73, 84 st. 5) -/
  odborWorks : Bool

/-- The body that takes the appeal and decides it. -/
inductive Body where
  | odbor
  | povjerenstvo
  deriving DecidableEq

inductive Reading where
  /-- the body of čl. 84 st. 5, by its name -/
  | named
  /-- whichever body does the Odbor's work at the time -/
  | standIn

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

/-- Čl. 62 st. 4 (quoted above) for one of the two kinds of decision it names, `k`. Conditions: such a decision, appealed within 15
days of receipt. Compliant: the body it names takes the appeal. -/
def art62 (r : Reading) (k : Decision) : Norm Appeal Body :=
  { source := src "čl. 62 st. 4"
    scope := fun a => a.decision = k ∧ a.days ≤ 15
    deontic := .duty fun a b => match r with
      | .named => b = .povjerenstvo
      | .standIn => b = if a.odborWorks then .odbor else .povjerenstvo }

/-- Čl. 84 st. 5 (quoted above): until the Odbor works, its tasks are the Povjerenstvo's. -/
def untilOdborWorks : Exception Appeal :=
  { source := src "čl. 84 st. 5", holds := fun a => a.odborWorks = false }

/-- Čl. 74 st. 1, 'o prizivima koji se izjave na odluke stegovnog povjerenstva'. The time limit is čl. 62 st. 4's (a late appeal is no
case of either). Compliant: the Odbor decides. -/
def art74Disciplinary : Norm Appeal Body :=
  { source := src "čl. 74 st. 1"
    scope := fun a => a.decision = .disciplinaryCouncil ∧ a.days ≤ 15
    exceptions := [untilOdborWorks]
    deontic := .duty fun _ b => b = .odbor }

/-- Čl. 74 st. 1, 'o svim prizivima koje se izjave na rješenja rukovoditelja tijela državne službe' (15 days: čl. 21 st. 4 too). -/
def art74Head : Norm Appeal Body :=
  { source := src "čl. 74 st. 1"
    scope := fun a => (a.decision = .headLightBreach ∨ a.decision = .headOther) ∧ a.days ≤ 15
    exceptions := [untilOdborWorks]
    deontic := .duty fun _ b => b = .odbor }

theorem governs {n : Norm Appeal Body} {a : Appeal} (he : n.exceptions = [untilOdborWorks]) (hs : n.scope a)
    (ho : a.odborWorks = true) : n.applies a := by
  refine ⟨hs, fun e h => ?_⟩
  rw [he] at h
  rw [List.mem_singleton.1 h]
  intro (hf : a.odborWorks = false)
  rw [ho] at hf; exact Bool.noConfusion hf

/-- Every timely appeal against a decision of the Stegovno vijeće is a collision once the Odbor works. -/
theorem collide_of (a : Appeal) (hd : a.decision = .disciplinaryCouncil) (ht : a.days ≤ 15) (ho : a.odborWorks = true) :
    Collide (art62 .named .disciplinaryCouncil) art74Disciplinary a :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hd, ht⟩, governs rfl ⟨hd, ht⟩ ho, fun _ h => Body.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness in words: the Odbor has been set up and works. The Stegovno vijeće punishes a civil servant for a serious breach, and
the servant appeals ten days after receiving the decision. Čl. 62 st. 4 sends the appeal to the Povjerenstvo, čl. 74 st. 1 has the Odbor
decide it. There is one second instance, so one of the provisions is not followed. Same act, same conditions, no clause. -/
theorem conflict : GenuineConflict (art62 .named .disciplinaryCouncil) art74Disciplinary :=
  ⟨⟨.disciplinaryCouncil, 10, true⟩, collide_of _ rfl (by decide) rfl,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- For light breaches čl. 62 st. 4 is the special rule. -/
theorem light_settled : Settled (art62 .named .headLightBreach) art74Head :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1, h.2⟩, ⟨.headOther, 10, true⟩, ⟨Or.inr rfl, by decide⟩, fun h => Decision.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Until the Odbor works there is no collision, on either reading. -/
theorem no_collision_before (r : Reading) (a : Appeal) (ho : a.odborWorks = false) :
    ¬ Collide (art62 r .disciplinaryCouncil) art74Disciplinary a :=
  not_collide_of_defeated_right ⟨untilOdborWorks, List.mem_singleton.2 rfl, ho⟩

/-- On the reading not taken nothing ever collides. -/
theorem no_collision_if_standIn (a : Appeal) :
    ¬ Collide (art62 .standIn .disciplinaryCouncil) art74Disciplinary a := by
  cases ho : a.odborWorks with
  | false => exact no_collision_before _ a ho
  | true =>
    intro h
    refine h.2.2 .odbor ⟨?_, rfl⟩
    show Body.odbor = if a.odborWorks then Body.odbor else Body.povjerenstvo
    rw [ho]; rfl

end BihLaw.Findings.Bih1301
