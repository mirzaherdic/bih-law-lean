import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0427: the grantor to invite electricity concessionaires to sign annexes "u roku od 90 dana od dana stupanja na snagu ovog zakona", a period that ended more than four years before the duty was written

Republika Srpska, Zakon o koncesijama (Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21; amendments
applied in `corpus/`, no official consolidated text), čl. 30b st. 2, inserted by 16/18 čl. 4 with the articles 30a to
30n on concession fees: "Koncesionare, proizvođače električne energije u hidroelektranama i termoelektranama koji do
stupanja na snagu ovog zakona imaju zaključene ugovore o koncesiji za izgradnju i korišćenje elektroenergetskih
objekata, koncendent će, u roku od 90 dana od dana stupanja na snagu ovog zakona, pozvati da pristupe sklapanju
aneksa ugovora o koncesijama radi usklađivanja njegovih odredaba sa ovim zakonom." čl. 30n, inserted by the same
article, gives the competent ministries 60 days in the same words (`defect_30n`).

**The reading.** Inside the act, "ovaj zakon" is the Zakon o koncesijama of 2013, whose entry into force čl. 70 fixes:
"Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“." (59/13 published
15 July 2013, `meta.json` `published`; in force 23 July 2013). Read so (`Reading.act`), the 90 days ended on
21 October 2013, more than four years before the National Assembly adopted 16/18 (8 February 2018) and before it
entered into force (3 March 2018, the eighth day after publication on 23 February 2018, its čl. 8). 16/18 has eight
articles: čl. 1 to 7 amend or insert provisions of the law, čl. 8 fixes its entry into force; no provision of its own
sets the period (read in the Assembly's adopted text, Broj: 02/1-021-95/18). The other reading
(`Reading.amendingLaw`) counts from 16/18's entry into force; the duty is then meetable (`amendingLaw_meetable`). The
finding rests on the first reading, as BIH-0409, BIH-0410 and BIH-0421 to BIH-0423 do.
-/

namespace BihLaw.Findings.Bih0427

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 59/13: published 15 July 2013 (`meta.json` `published`), in force on the eighth day (čl. 70). -/
def published59 : Date := ⟨2013, 7, 15⟩
def inForce59 : Date := published59.addDays 8
theorem inForce59_eq : inForce59 = ⟨2013, 7, 23⟩ := by decide +kernel

/-- 16/18: adopted by the National Assembly on 8 February 2018 (Broj: 02/1-021-95/18, the adopted text), published on
23 February 2018 (`meta.json` notes), in force on the eighth day after publication (its čl. 8). -/
def adopted16 : Date := ⟨2018, 2, 8⟩
def published16 : Date := ⟨2018, 2, 23⟩
def inForce16 : Date := published16.addDays 8
theorem inForce16_eq : inForce16 = ⟨2018, 3, 3⟩ := by decide +kernel

/-- The day a period of `n` days "od dana stupanja na snagu ovog zakona" ends, on each reading. -/
def deadline (r : Reading) (n : Nat) : Date :=
  match r with
  | .act => inForce59.addDays n
  | .amendingLaw => inForce16.addDays n

theorem deadline_act_90 : deadline .act 90 = ⟨2013, 10, 21⟩ := by decide +kernel
theorem deadline_act_60 : deadline .act 60 = ⟨2013, 9, 21⟩ := by decide +kernel
theorem deadline_amendingLaw_90 : deadline .amendingLaw 90 = ⟨2018, 6, 1⟩ := by decide +kernel
theorem deadline_amendingLaw_60 : deadline .amendingLaw 60 = ⟨2018, 5, 2⟩ := by decide +kernel

/-- An addressee on a day. -/
structure Situation where
  /-- čl. 30b st. 2: "koncendent" (the Government or the assembly of a local self-government unit that granted the
  concession, čl. 5 tač. a), facing a concessionaire that produces electricity in a hydro or thermal power plant -/
  grantorOfPowerProducer : Bool
  /-- the concessionaire's contract for building and using electricity facilities was concluded before 23 July 2013,
  so before the entry into force "ovog zakona" on either reading -/
  contractBefore2013 : Bool
  /-- čl. 30n: "Nadležna ministarstva za predmetne koncesije navedene u Glavi V odjeljak 1." -/
  ministry : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o koncesijama",
    gazette := "Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21",
    article }

/-- čl. 30b st. 2 (quoted above).

Conditions encoded: the addressee is the grantor of a concession to a producer of electricity in a hydro or thermal
power plant whose contract was concluded "do stupanja na snagu ovog zakona" (a contract concluded before 23 July 2013
is such on either reading), on a day the paragraph governs (from 16/18's entry into force, 3 March 2018; it did not
exist before). No exception is written elsewhere.

Complying (conduct: the day the concessionaire is invited): a calendar day no later than the last day of the 90 days,
and not before the provisions the annexes are to align the contract with were adopted by the National Assembly: the
fees of čl. 30b st. 1 (and čl. 30a, 32 st. 3, 32a), which 16/18 wrote, adopted on 8 February 2018. An invitation to
align a contract with provisions that are not yet a law's is not the invitation the paragraph asks for; any later
bound (publication, entry into force) only makes compliance harder. -/
def inviteAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 30b st. 2",
    enacted := 20180303,
    scope := fun s => s.grantorOfPowerProducer = true ∧ s.contractBefore2013 = true ∧ inForce16 ≤ s.day,
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r 90 ∧ adopted16 ≤ d }

/-- The paragraph on the reading the finding rests on. -/
def invite : Norm Situation Date := inviteAt .act

/-- The witness: the grantor on 3 March 2018, the day čl. 30b enters into force, of a concession to a hydro power
plant whose contract was concluded before 23 July 2013. The paragraph governs it; complying would need the invitation
sent by 21 October 2013 and not before 8 February 2018, and no day is both. -/
def witness : Situation :=
  { grantorOfPowerProducer := true, contractBefore2013 := true, ministry := false, day := ⟨2018, 3, 3⟩ }

theorem defect : ImpossibleDuty invite := by
  refine (impossibleDuty_iff (n := invite) rfl).2
    ⟨witness, ⟨⟨rfl, rfl, by decide +kernel⟩, by simp [invite, inviteAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act 90) (b := adopted16) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 16/18's entry into force (to 1 June 2018), the duty can be met in every situation it
governs (invitation sent on 2 April 2018, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (inviteAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := inviteAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2018, 4, 2⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- čl. 30n: "Nadležna ministarstva za predmetne koncesije navedene u Glavi V odjeljak 1. pododjeljci od 1.1 do 1.6
ovog zakona obavezna su da u roku od 60 dana od dana stupanja na snagu ovog zakona donesu pravilnike o kriterijumima
za određivanje visine koncesione naknade i visine garancija, kao i o načinu raspodjele koncesione naknade za
korišćenje, ukoliko se koncesiona djelatnost obavlja na teritoriji više jedinica lokalne samouprave." ('1.6' since
111/21 čl. 2; 16/18 wrote '1.5'.)

Conditions encoded: the addressee is a competent ministry, on a day the article governs (from 3 March 2018).
Complying: the rulebook adopted on a calendar day no later than the last day of the 60 days and not before the
provisions on fees and their distribution it implements were adopted (čl. 30a to 30m and 32 st. 3 as 16/18 wrote
them, 8 February 2018). -/
def rulebooksAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 30n",
    enacted := 20180303,
    scope := fun s => s.ministry = true ∧ inForce16 ≤ s.day,
    deontic := .duty fun _ d => d.Valid ∧ d ≤ deadline r 60 ∧ adopted16 ≤ d }

/-- čl. 30n on the same reading is impossible too, for a competent ministry on 3 March 2018 (the rulebooks were due
by 21 September 2013). -/
theorem defect_30n : ImpossibleDuty (rulebooksAt .act) := by
  refine (impossibleDuty_iff (n := rulebooksAt .act) rfl).2
    ⟨{ witness with grantorOfPowerProducer := false, ministry := true }, ⟨⟨rfl, by decide +kernel⟩,
      by simp [rulebooksAt]⟩, ?_⟩
  intro d ⟨_, h1, h2⟩
  exact not_between (a := deadline .act 60) (b := adopted16) (by decide +kernel) ⟨h1, h2⟩

theorem rulebooks_amendingLaw_meetable : ¬ ImpossibleDuty (rulebooksAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := rulebooksAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2018, 4, 2⟩, by decide +kernel, by decide +kernel, by decide +kernel⟩

end BihLaw.Findings.Bih0427
