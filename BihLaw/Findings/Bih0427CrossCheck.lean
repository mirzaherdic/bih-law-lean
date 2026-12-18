import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0427, cross-check (MH-564)

Second formalization, written without reading `BihLaw.Findings.Bih0427` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-564 and the text in
`corpus/rs/zakon-o-koncesijama/` (59/13 with 16/18, 70/20 and 111/21 applied by the project, not an
official consolidation; the dates are those its `meta.json` records).

**The texts** (Zakon o koncesijama, Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21):

* čl. 30b, inserted into the act by 16/18 čl. 4 (the corpus edit list), in division V, subsection 1.1
  "Koncesione naknade u oblasti elektroenergetike, energenata, rudarstva i geologije":
  st. 1 "Koncesiona naknada za korišćenje elektroenergetskih objekata iznosi: a) za hidroelektrane,
  vjetroelektrane i solarne elektrane 0,0055 KM po proizvedenom kilovat-satu (kWh) …, b) za termoelektrane
  0,0033 KM po proizvedenom kilovat-satu (kWh) …"
  st. 2 "Koncesionare, proizvođače električne energije u hidroelektranama i termoelektranama koji do
  stupanja na snagu ovog zakona imaju zaključene ugovore o koncesiji za izgradnju i korišćenje
  elektroenergetskih objekata, koncendent će, u roku od 90 dana od dana stupanja na snagu ovog zakona,
  pozvati da pristupe sklapanju aneksa ugovora o koncesijama radi usklađivanja njegovih odredaba sa ovim
  zakonom."
* čl. 70: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
  Srpske“."
* čl. 5 t. a): "koncendent je Vlada Republike Srpske (u daljem tekstu: Vlada), u ime Republike ili skupština
  jedinice lokalne samouprave, u ime jedinice lokalne samouprave": the addressee.
* čl. 30n (inserted by 16/18 čl. 4, "1.5" changed to "1.6" by 111/21) gives the ministries "60 dana od dana
  stupanja na snagu ovog zakona" for the fee rulebooks: the same words, read the same way; not a condition of
  čl. 30b st. 2.

**Dates** (`meta.json`): 59/13 published 15 July 2013, so in force on 23 July 2013 (čl. 70, eighth day, the
day of publication not counted: `Date.addDays 8`); 90 days from that day end on 21 October 2013
(`periodEnd`). 16/18 published 23 February 2018 and in force on the eighth day after publication (as
`meta.json` records; its article on entry into force is not part of the act's text): 3 March 2018, the day
čl. 30b joins the act (`dutyStart`). The proof holds for any count of the 90 days that ends before
3 March 2018 (`impossible_of_periodEnd`).

**Scope.** Read in the act, "koji do stupanja na snagu ovog zakona imaju zaključene ugovore" is a
concessionaire whose contract was concluded before 23 July 2013 (`contractBefore`); such a contract was
concluded before 3 March 2018 too, so the witness is in the scope on either reading. The concessionaire
produces electricity in a hydro or thermal power plant (`hydroOrThermal`) under a concession contract for
the construction and use of electricity facilities (`constructionAndUse`).

**What complying means.** The grantor invites the concessionaire to conclude an annex aligning the contract
with the act (`invites`), on a day `inviteDay` within the period. What is possible: čl. 30b governs only from
3 March 2018, and the annex is to align the contract with the act as 16/18 left it, chiefly the fees of
st. 1, which 16/18 wrote. The situation is the grantor on 3 March 2018 with such a concessionaire not yet
invited (`notInvitedAtStart`): the invitation is made on that day or later (`dutyStart ≤ inviteDay`).

**The defect.** The grantor must invite by 21 October 2013 and can invite only from 3 March 2018: no conduct
complies (`defect`). Every such concessionaire is a case (`impossibleAt_of_case`).

**Reading.** čl. 30b is an article *of the act* (16/18 inserts it into the Zakon o koncesijama), so "stupanja
na snagu ovog zakona" is the act's entry into force under čl. 70, as "sa ovim zakonom" in the same sentence is
the act. Read as the entry into force of 16/18, the duty is meetable (`amending_law_reading_meetable`): the
legislator very likely meant that. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0427CrossCheck

open BihLaw

/-- 59/13, published 15 July 2013 (`meta.json` "published", the gazette page header). -/
def published59_13 : Date := ⟨2013, 7, 15⟩

/-- The act's entry into force (čl. 70): the eighth day after publication. -/
def inForce59_13 : Date := published59_13.addDays 8

theorem inForce59_13_eq : inForce59_13 = ⟨2013, 7, 23⟩ := by decide

/-- "u roku od 90 dana od dana stupanja na snagu ovog zakona", read in the act. -/
def periodEnd : Date := inForce59_13.addDays 90

theorem periodEnd_eq : periodEnd = ⟨2013, 10, 21⟩ := by decide +kernel

/-- 16/18, published 23 February 2018 (`meta.json` notes). -/
def published16_18 : Date := ⟨2018, 2, 23⟩

/-- 16/18's entry into force (eighth day after publication): the day čl. 30b joins the act. -/
def dutyStart : Date := published16_18.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2018, 3, 3⟩ := by decide

/-- The grantor and one concessionaire under čl. 30b st. 2, on the day the article enters into force. -/
structure Situation where
  /-- "koncendent" (čl. 5 t. a)) -/
  grantor : Bool
  /-- "proizvođače električne energije u hidroelektranama i termoelektranama" -/
  hydroOrThermal : Bool
  /-- "ugovore o koncesiji za izgradnju i korišćenje elektroenergetskih objekata" -/
  constructionAndUse : Bool
  /-- "koji do stupanja na snagu ovog zakona imaju zaključene ugovore": concluded before 23 July 2013 -/
  contractBefore : Bool
  /-- the grantor has not invited this concessionaire before the day čl. 30b enters into force -/
  notInvitedAtStart : Bool

/-- What the grantor does: the day it invites the concessionaire, and whether the invitation is to conclude
an annex aligning the contract with the act ("radi usklađivanja njegovih odredaba sa ovim zakonom"). -/
structure Conduct where
  inviteDay : Date
  invites : Bool

def zk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o koncesijama",
    gazette := "Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21",
    article }

/-- Complying with čl. 30b st. 2 when the period ends on `p`: the invitation to the annex, on a day the duty
governs (the fees of st. 1 exist) and within the period. -/
def CompliantBy (p : Date) (_ : Situation) (c : Conduct) : Prop :=
  c.invites = true ∧ dutyStart ≤ c.inviteDay ∧ c.inviteDay ≤ p

/-- čl. 30b st. 2, with the period ending on `p`. Conditions: the grantor; a concessionaire producing
electricity in a hydro or thermal power plant; a concession contract for the construction and use of
electricity facilities, concluded before the act's entry into force. No exception is written. -/
def inviteDutyBy (p : Date) : Norm Situation Conduct :=
  { source := zk "čl. 30b st. 2"
    enacted := 20180303
    scope := fun s => s.grantor = true ∧ s.hydroOrThermal = true ∧ s.constructionAndUse = true ∧
      s.contractBefore = true ∧ s.notInvitedAtStart = true
    deontic := .duty (CompliantBy p) }

/-- čl. 30b st. 2 as written: 90 days from the act's entry into force, 21 October 2013. -/
def inviteDuty : Norm Situation Conduct := inviteDutyBy periodEnd

/-- The witness: the grantor on 3 March 2018 with a hydro power plant's concessionaire under a contract of
before 23 July 2013, not yet invited. -/
def witness : Situation :=
  { grantor := true, hydroOrThermal := true, constructionAndUse := true, contractBefore := true,
    notInvitedAtStart := true }

theorem impossibleAt_of_case {p : Date} (hp : p < dutyStart) (s : Situation)
    (h : s.grantor = true ∧ s.hydroOrThermal = true ∧ s.constructionAndUse = true ∧
      s.contractBefore = true ∧ s.notInvitedAtStart = true) :
    ImpossibleDutyAt (inviteDutyBy p) s := by
  refine ⟨⟨h, fun _ h => by cases h⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

/-- For any count of the 90 days that ends before 3 March 2018. -/
theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (inviteDutyBy p) :=
  ⟨witness, impossibleAt_of_case hp witness ⟨rfl, rfl, rfl, rfl, rfl⟩⟩

/-- čl. 30b st. 2 as written is an impossible duty: the period ended on 21 October 2013, the duty arose on
3 March 2018. -/
theorem defect : ImpossibleDuty inviteDuty := by
  show ImpossibleDuty (inviteDutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- The reading not taken: 90 days from 16/18's entry into force. Read so, the grantor complies by inviting
on 3 March 2018. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (inviteDutyBy (dutyStart.addDays 90)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (dutyStart.addDays 90)) rfl
    fun _ _ => ⟨⟨dutyStart, true⟩, rfl, Nat.le_refl _, by decide +kernel⟩

end BihLaw.Findings.Bih0427CrossCheck
