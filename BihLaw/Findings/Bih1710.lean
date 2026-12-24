import BihLaw.Defeasible

/-!
# BIH-1710 (rejected): residence of an alien placed in the asylum centre, reported within 12 hours or within three days

State Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23) and Zakon o azilu (11/16, 16/16). Examined in MH-1262.

* Aliens law čl. 103 st. 6: "Adresu boravišta stranaca koji su smješteni u centru za prihvat i smještaj tražilaca azila, centru za smještaj žrtava
  trgovine ljudima, … te stranaca koji su smješteni u zatvoru ili pritvoru nadležna institucija ili pravno lice prijavljuje Službi u roku od 12 sati od
  trenutka smještaja." Added by 63/23 čl. 51 (15. 9. 2023, in force on the eighth day, čl. 69).
* Asylum law čl. 38 st. 1: "Za stranca koji je iskazao namjeru podnošenja zahtjeva za azil, a smješten je u centar za prihvat i smještaj tražitelja
  azila, službeno lice centra prijavljuje boravak nadležnoj organizacionoj jedinici Službe ili policijskoj upravi/stanici u roku od tri dana od dana
  prihvata i smještaja lica." In force since 27. 2. 2016.
* Aliens law čl. 127: chapters II to VI, but for čl. 100, 101, 102 and 109, do not apply to a person who has applied for international protection.

**Reading.** St. 6 lists separate places, each a case of its own. For the asylum centre it has the case of čl. 38 st. 1: the centre places aliens who
have expressed the intention to seek asylum (asylum law čl. 34 st. 1, 2), and čl. 127 takes out those who have applied. So the 2023 rule and the 2016
rule have one and the same case, and the later one names it. *Lex posterior* settles the pair: 12 hours, to the Service. The usual doubt about a later
general law does not arise, since the legislature named the asylum centre itself.

Taken as one rule on all the places it lists, st. 6 would be wider than čl. 38 st. 1, and the two priority rules would point opposite ways
(`unsettled_if_one_rule`). The prisons and shelters in the list have nothing to do with the asylum centre, so that reading is not taken.
-/

namespace BihLaw.Findings.Bih1710

open BihLaw

/-- The places čl. 103 st. 6 lists. -/
inductive Place where
  | asylumCentre
  | traffickingShelter
  | otherInstitution
  | prison
  deriving DecidableEq, Repr

/-- An alien placed there. In the asylum centre: one who has expressed the intention to seek asylum. -/
structure Placement where
  place : Place
  /-- has already applied for international protection -/
  applied : Bool
  deriving DecidableEq, Repr

/-- The report: hours after the placement, and whether to the Service (otherwise to the police). -/
structure Report where
  hours : Nat
  toService : Bool
  deriving DecidableEq, Repr

def aliensLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

/-- Čl. 103 st. 6 for the asylum centre, with the exception of čl. 127. -/
def twelveHours : Norm Placement Report :=
  { source := aliensLaw "čl. 103 st. 6"
    enacted := 20230923
    scope := fun s => s.place = .asylumCentre
    exceptions := [{ source := aliensLaw "čl. 127", holds := fun s => s.applied = true }]
    deontic := .duty fun _ r => r.hours ≤ 12 ∧ r.toService = true }

/-- Asylum law čl. 38 st. 1, as leave to report until the third day, to the Service or the police (three days counted as 72 hours at least). -/
def threeDays : Norm Placement Report :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o azilu",
        gazette := "Službeni glasnik BiH 11/16, 16/16", article := "čl. 38 st. 1" }
    enacted := 20160227
    scope := fun s => s.place = .asylumCentre
    deontic := .permission fun _ r => r.hours ≤ 72 }

/-- They collide: a report on the second day. -/
theorem collide : Collide threeDays twelveHours ⟨.asylumCentre, false⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ⟨30, true⟩, (by decide : 30 ≤ 72), fun h => absurd h.1 (by decide)⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- The later rule on the same case prevails, and no rule points the other way. -/
theorem settled : Settled twelveHours threeDays := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id fun h => h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Rank.noConfusion h.2.1
    · exact h

/-- The rejection: lex posterior decides every collision. -/
theorem not_genuine : ¬ GenuineConflict threeDays twelveHours :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The reading not taken: st. 6 as one rule on every place it lists. -/
def twelveHoursEverywhere : Norm Placement Report :=
  { twelveHours with scope := fun _ => True }

/-- Then čl. 38 st. 1 would be special and st. 6 later, and nothing would settle them. -/
theorem unsettled_if_one_rule :
    ¬ Settled threeDays twelveHoursEverywhere ∧ ¬ Settled twelveHoursEverywhere threeDays :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => trivial, ⟨.prison, false⟩, trivial, fun h => Place.noConfusion h⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih1710
