import BihLaw.Defeasible

/-!
# BIH-3065: short-stay visa at the border without travel health insurance (state Zakon o strancima čl. 31 st. 2, 3, 37 st. 1 tač. a vs rulebook čl. 14 st. 4)

Formalized in MH-2122.

**The law**, čl. 31 st. 2: 'Za izdavanje vize za kratkoročni boravak (Viza C) podnosilac zahtjeva dužan je, osim dokaza o putnom zdravstvenom osiguranju …, uz zahtjev priložiti dokaz kojim opravdava svrhu i uslove namjeravanog boravka'.
'Osim' means 'besides': st. 3 speaks of the 'obaveze dostavljanja dokaza o putnom zdravstvenom osiguranju'. St. 3 exempts holders of diplomatic passports and lets professional groups be exempted that already have the insurance through their work.
Čl. 37 st. 1 tač. a: the application is refused if the foreigner 'ne ispunjava uslove za izdavanje vize iz člana 31.'

**The rulebook**, čl. 14 st. 4: 'Ako se zahtjev za vizu podnosi na granici, stranac ne mora imati putničko zdravstveno osiguranje ako takvo osiguranje nije moguće pribaviti na tom graničnom prelazu ili iz humanitarnih razloga.'

**Does čl. 31 reach a visa at the border?** Yes, on the law's own words:
* čl. 34 st. 6 lets the Border Police issue there a 'vizu za kratkoročni boravak (Viza C)', the visa čl. 31 st. 2 is about, and departs only from st. 1 and 2 of its own article (who issues, and before entry);
* čl. 34 st. 7 says the visa may be issued 'samo pod uslovom' that three conditions are met: each is necessary, and the text does not say that they are enough;
* čl. 37 st. 1 lists the grounds of refusal for every application and has one that only an application at the border can meet (tač. h), beside tač. a on čl. 31;
* čl. 39 st. 1 tač. l annuls or revokes any visa of a foreigner who 'nema valjano putno zdravstveno osiguranje', with no exception for one issued at the border.
The reading not taken (čl. 34 st. 7 is complete): `no_collision_if_border_list_complete`.

**Where the law itself opens a way**, each an exception of the duty: čl. 31 st. 3 (above); čl. 37 st. 3 (a visa for humanitarian reasons, in the interest of BiH or under international obligations); čl. 20 (a treaty, or a decision of the Council of Ministers, a court or a
prosecutor's office); čl. 124 st. 1 (diplomatic status); čl. 127 (applicants for international protection). The witness is none of these. The rulebook's second case, humanitarian reasons, is therefore not claimed.

**The power to make the rulebook**, čl. 40 st. 6: it regulates the 'izdavanje vize na granici' and 'druga pitanja o uslovima ulaska'. It does not say that a condition of the law may be lifted; where the law allows a bylaw to add conditions or to exempt, it says so (čl. 19 st. 6, čl. 31 st. 3).

**Priority.** A bylaw against a law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`). Dates are therefore not given.
-/

namespace BihLaw.Findings.Bih3065

open BihLaw

structure Application where
  /-- a short-stay visa (Viza C), not an airport transit visa -/
  visaC : Bool
  /-- filed at the border (čl. 34 st. 6) -/
  atBorder : Bool
  /-- travel health insurance can be obtained at that crossing -/
  insuranceObtainableThere : Bool
  humanitarianReasons : Bool
  /-- in the interest of BiH or under accepted international obligations (čl. 37 st. 3) -/
  interestOrObligation : Bool
  diplomaticPassport : Bool
  /-- of a professional group exempted because it already has the insurance (čl. 31 st. 3) -/
  exemptedGroup : Bool
  /-- admitted under čl. 20 by a treaty or a decision -/
  specialConditions : Bool
  /-- diplomatic status (čl. 124 st. 1) or an applicant for international protection (čl. 127) -/
  outsideTheLaw : Bool
  deriving Repr

/-- The application the foreigner makes. -/
structure Conduct where
  proofOfInsurance : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def exemptions : List (Exception Application) :=
  [ { source := law "čl. 31 st. 3", holds := fun s => s.diplomaticPassport = true ∨ s.exemptedGroup = true },
    { source := law "čl. 37 st. 3", holds := fun s => s.humanitarianReasons = true ∨ s.interestOrObligation = true },
    { source := law "čl. 20", holds := fun s => s.specialConditions = true },
    { source := law "čl. 124 st. 1, čl. 127", holds := fun s => s.outsideTheLaw = true } ]

/-- Law čl. 31 st. 2 (quoted above): the applicant for a Visa C must give proof of the insurance; without it the application is refused (čl. 37 st. 1 tač. a). -/
def insuranceRequired : Norm Application Conduct :=
  { source := law "čl. 31 st. 2"
    scope := fun s => s.visaC = true
    exceptions := exemptions
    deontic := .duty fun _ c => c.proofOfInsurance = true }

/-- Rulebook čl. 14 st. 4 (quoted above): at the border the foreigner may apply without it, if it cannot be obtained there or for humanitarian reasons. -/
def insuranceNotNeeded : Norm Application Conduct :=
  { source := { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
                gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 14 st. 4" }
    scope := fun s => s.atBorder = true ∧ (s.insuranceObtainableThere = false ∨ s.humanitarianReasons = true)
    deontic := .permission fun _ _ => True }

def technician : Application :=
  { visaC := true, atBorder := true, insuranceObtainableThere := false, humanitarianReasons := false, interestOrObligation := false,
    diplomaticPassport := false, exemptedGroup := false, specialConditions := false, outsideTheLaw := false }

theorem not_exempted : ∀ e ∈ exemptions, ¬ e.holds technician := by
  simp [exemptions, technician]

theorem collide : Collide insuranceNotNeeded insuranceRequired technician :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, ⟨rfl, not_exempted⟩, { proofOfInsurance := false }, trivial, fun h => Bool.noConfusion h⟩

/-- The witness in words: a technician called to an urgent repair, which could not be foreseen, applies at the border for a Visa C (čl. 34 st. 6, serious professional reasons) and has no travel health insurance; none is sold at that crossing. The
technician's reason is not humanitarian, and no exemption of the law applies. The rulebook says the insurance is not needed; the law requires proof of it and orders refusal without it. -/
theorem conflict : GenuineConflict insuranceNotNeeded insuranceRequired :=
  ⟨technician, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails insuranceRequired insuranceNotNeeded technician :=
  (superior_beats_posterior (a := insuranceRequired) (b := insuranceNotNeeded) rfl (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- Control: where the reason is humanitarian the law opens its own way (čl. 37 st. 3) and nothing collides. -/
theorem no_collision_humanitarian (s : Application) (h : s.humanitarianReasons = true) : ¬ Collide insuranceNotNeeded insuranceRequired s :=
  fun hc => hc.2.1.2 { source := law "čl. 37 st. 3", holds := fun s => s.humanitarianReasons = true ∨ s.interestOrObligation = true }
    (List.mem_cons_of_mem _ (List.mem_cons.2 (Or.inl rfl))) (Or.inl h)

/-- The reading not taken: čl. 34 st. 7 lists all conditions of a visa at the border, so čl. 31 does not apply there. -/
def insuranceRequiredElsewhere : Norm Application Conduct :=
  { insuranceRequired with exceptions := { source := law "čl. 34 st. 7", holds := fun s => s.atBorder = true } :: exemptions }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_border_list_complete : ¬ GenuineConflict insuranceNotNeeded insuranceRequiredElsewhere :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_cons.2 (Or.inl rfl)) h.1.1.1.1

end BihLaw.Findings.Bih3065
