import BihLaw.Defeasible

/-!
# BIH-4483, cross-check (MH-3975)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

Canton (Županija Zapadnohercegovačka), law on supplementary rights, čl. 8: a holder of a war honour is a citizen who was given
one of six honours: 'Medalja otpora' and five Croatian orders. Čl. 31 st. 1: the persons of čl. 1 in social need and in
exceptional circumstances caused by force majeure have the right to a one-off aid.

Federation, law on the special rights of holders of war honours, čl. 2 st. 1: the same definition, nearly word for word, with
twenty honours, 'Značka "Zlatni ljiljan"' the first. Čl. 3 st. 1: these persons 'imaju pravo na sva prava regulirana Zakonom o
pravima branilaca … i drugim propisima iz oblasti boračko-invalidske zaštite, kao i pravo na: … 5. prioritet pri zapošljavanju
pod jednakim uvjetima; …'. Čl. 4: the cantons lay down the rights of tač. 1 to 13 by the holder's residence.

The canton's law is a rule 'iz područja braniteljsko-invalidske zaštite' by its own words (čl. 1). 'Sva prava' is read as: a
holder is a person entitled under those rules, and the conditions of each single right (need, no other basis) stay. If the
holder also had to be in a class of the canton's law, the opening words would give nothing, since whoever is in the class has
the right already. An inference; `no_collision_if_class_kept` is the other reading. `conflict_priority` does not rest on it:
there the federal law names the right itself.

Added after the comparison with the first module. The text also speaks for the other reading: čl. 3 st. 1 goes on 'kao i pravo
na', and tač. 1 and 4 give care by another person and health care as for disabled veterans, which the opening words would
already give if they put every holder among the persons entitled. And `conflict_priority` falls if the canton's priority is
only a further right beside the federal one, the ground on which BIH-4484 was rejected.
-/

namespace BihLaw.Findings.Bih4483CrossCheck

/-- The honours of federal čl. 2 st. 1. -/
inductive Honour where
  | znackaZlatniLjiljan | ordenSlobode | ordenHerojaOslobodilackogRata | ordenOslobodjenja
  | ordenZlatnogGrbaSaMacevima | ordenZlatnogLjiljanaSaZlatnimVijencem | ordenZlatnogLjiljanaSaSrebrenimVijencem
  | medaljaZaHrabrost | medaljaPobjede | medaljaOtpora | medaljaZaVojneZasluge | policijskaMedaljaZaHrabrost
  | zlatnaPolicijskaZnackaZvijezda | srebrenaPolicijskaZvijezda | srebreniStit
  | redHrvatskogTrolista | redBanaJelacica | redNikoleSubicaZrinjskog | redKnezaDomagojaSOgrlicom | redHrvatskogPletera
  deriving DecidableEq

/-- Canton čl. 8 tač. a to f. -/
def cantonalList : Honour → Bool
  | .medaljaOtpora | .redHrvatskogTrolista | .redBanaJelacica | .redNikoleSubicaZrinjskog
  | .redKnezaDomagojaSOgrlicom | .redHrvatskogPletera => true
  | _ => false

/-- A holder of one honour who asks for the one-off aid, or for priority in employment. -/
structure Holder where
  honour : Honour
  /-- 'državljanin Bosne i Hercegovine'. -/
  citizen : Bool
  /-- Given in accordance with the rules, for courage or merit between 18. 9. 1991 and 23. 12. 1995 (both laws). -/
  givenForWarMerit : Bool
  /-- 'dodijeljena ili uručena do 01.02.2000. godine' (federal čl. 1). -/
  givenBy1Feb2000 : Bool
  residesInCanton : Bool
  /-- Belongs to another class of canton čl. 1: disabled veteran, demobilised defender of čl. 9, or family member. -/
  inAnotherClass : Bool
  /-- 'u stanju socijalne potrebe i u izvanrednim okolnostima prouzročenim višom silom' (canton čl. 31 st. 1). -/
  inNeedByForceMajeure : Bool
  /-- 'sukladno osiguranim proračunskim sredstvima': the canton's budget has the means. -/
  budgetSecured : Bool
  /-- 'nezaposlene osobe', with conditions equal to another candidate's, and priority not used before (canton čl. 32 st. 1, 3). -/
  unemployedEqualCandidate : Bool
  /-- Can obtain the right on another basis (canton čl. 49 st. 1). -/
  hasOtherBasis : Bool
  /-- A ground of canton čl. 50, or of čl. 36 or 37 of the federal defenders' law, to which federal čl. 17 st. 1 sends. -/
  barred : Bool

structure Ruling where
  /-- The one-off aid of canton čl. 31 st. 1 is given. -/
  aid : Bool
  /-- Priority in employment is recognised. -/
  priority : Bool
  deriving DecidableEq

def cantonLaw (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji"
  gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22"
  article := article

def honoursLaw (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
  gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26"
  article := article

/-- Canton čl. 8 with čl. 1: an honour outside the list makes no holder, and who is in no other class of čl. 1 is not among the
'Osobe iz članka 1.' to whom the law gives its rights. -/
def outsideCantonalLaw (h : Holder) : Prop :=
  h.residesInCanton = true ∧ cantonalList h.honour = false ∧ h.inAnotherClass = false

/-- Canton čl. 8, 31 st. 1: the aid is for the persons of čl. 1; a holder of an honour outside the list is refused. -/
def canton : Norm Holder Ruling where
  source := cantonLaw "čl. 8; čl. 31 st. 1"
  enacted := 20200222
  scope := outsideCantonalLaw
  deontic := .duty fun _ c => c.aid = false

/-- Federal čl. 1, 2 st. 1, 17 st. 1: whom the federal law covers. -/
def federalHolder (h : Holder) : Prop :=
  h.citizen = true ∧ h.givenForWarMerit = true ∧ h.givenBy1Feb2000 = true ∧ h.barred = false

/-- Federal čl. 3 st. 1, opening words: 'imaju pravo na sva prava regulirana … drugim propisima iz oblasti boračko-invalidske
zaštite'. The conditions of the aid itself (canton čl. 31 st. 1, 49 st. 1) are kept. -/
def federation : Norm Holder Ruling where
  source := honoursLaw "čl. 2 st. 1; čl. 3 st. 1"
  enacted := 20051223
  scope := fun h => federalHolder h ∧ h.residesInCanton = true ∧ h.inNeedByForceMajeure = true ∧
    h.budgetSecured = true ∧ h.hasOtherBasis = false
  deontic := .duty fun _ c => c.aid = true

/-- A woman living in Grude, a citizen of BiH, was given the badge 'Zlatni ljiljan' in 1994 for her service in the Army of the
Republic of BiH. She is no disabled veteran and in no other class of the canton's law. A flood has left her in social need, the
canton's budget has the means, and she gets no aid on another basis. She is also unemployed and applies for a post on equal
terms. -/
def witness : Holder where
  honour := .znackaZlatniLjiljan
  citizen := true
  givenForWarMerit := true
  givenBy1Feb2000 := true
  residesInCanton := true
  inAnotherClass := false
  inNeedByForceMajeure := true
  budgetSecured := true
  unemployedEqualCandidate := true
  hasOtherBasis := false
  barred := false

theorem canton_applies : canton.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [canton, outsideCantonalLaw, witness, cantonalList])

theorem federation_applies : federation.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [federation, federalHolder, witness])

/-- The holder of `witness` is refused the aid, since her badge is not on the canton's list, and has the right to it as a holder
of an honour on the federal list. The laws are of two legal orders and neither gives way to the other. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨witness, ⟨canton_applies, federation_applies, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.symm.trans h2)

/-- Canton čl. 32 st. 1: priority is for unemployed 'osobe iz članka 1.', holders of honours under tač. c. -/
def cantonPriority : Norm Holder Ruling where
  source := cantonLaw "čl. 8; čl. 32 st. 1"
  enacted := 20200222
  scope := outsideCantonalLaw
  deontic := .duty fun _ c => c.priority = false

/-- Federal čl. 3 st. 1 tač. 5 ('prioritet pri zapošljavanju pod jednakim uvjetima'), 4 ('propisat će kantoni prema posljednjem
mjestu prebivališta korisnika prava prema ovom Zakonu'): the right is named by the federal law, for every holder of its list. -/
def federationPriority : Norm Holder Ruling where
  source := honoursLaw "čl. 2 st. 1; čl. 3 st. 1 tač. 5; čl. 4"
  enacted := 20051223
  scope := fun h => federalHolder h ∧ h.residesInCanton = true ∧ h.unemployedEqualCandidate = true ∧
    h.hasOtherBasis = false
  deontic := .duty fun _ c => c.priority = true

/-- The same collision on a right the federal law names itself, so without the reading of 'sva prava'. -/
theorem conflict_priority : GenuineConflict cantonPriority federationPriority := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl canton_applies.1,
    Norm.applies_of_no_exceptions rfl (by simp [federationPriority, federalHolder, witness]), ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.symm.trans h2)

/-- Control: for the six honours of the canton's list nothing collides. -/
theorem no_collision_on_cantonal_list {h : Holder} (hl : cantonalList h.honour = true) : ¬ Collide canton federation h :=
  fun hc => Bool.noConfusion (hc.1.1.2.1.symm.trans hl)

/-- The reading not taken: 'sva prava regulirana … drugim propisima' gives those rights only to who is also in a class of the
rule that gives them. -/
def federationClassKept : Norm Holder Ruling :=
  { federation with scope := fun h => federation.scope h ∧ (cantonalList h.honour = true ∨ h.inAnotherClass = true) }

theorem no_collision_if_class_kept (h : Holder) : ¬ Collide canton federationClassKept h := by
  intro hc
  rcases hc.2.1.1.2 with hl | hl
  · exact Bool.noConfusion (hc.1.1.2.1.symm.trans hl)
  · exact Bool.noConfusion (hc.1.1.2.2.symm.trans hl)

end BihLaw.Findings.Bih4483CrossCheck
