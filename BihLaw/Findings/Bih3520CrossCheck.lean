import BihLaw.Findings.Bih3519CrossCheck

/-!
# BIH-3520, cross-check (MH-2524)

Second formalization, made from the claim and the articles alone.

Brčko: the same pair as in RS. Zakon o upravnom postupku čl. 195 st. 7 counts the time for the claim of a party wrongly told that it
may appeal from delivery of the ruling that rejected the appeal; Zakon o upravnim sporovima čl. 17 st. 2 from delivery of the act,
and čl. 23 st. 1 tač. 1 has a late claim rejected. The situations and the two forms of rule are those of the cross-check of BIH-3519.
-/

namespace BihLaw.Findings.Bih3520CrossCheck

open BihLaw.Findings.Bih3519CrossCheck

def procedureSource : Source :=
  { jurisdiction := .brcko
    rank := .law
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19"
    article := "čl. 195 st. 7" }

def disputesSource : Source :=
  { jurisdiction := .brcko
    rank := .law
    act := "Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko Distrikta BiH 4/00, 1/01"
    article := "čl. 17 st. 2; čl. 23 st. 1 tač. 1" }

/-- Zakon o upravnom postupku čl. 195 st. 7: "Kad protiv rješenja nije moguće izjaviti žalbu a stranka je pogrešno upućena da se
protiv tog rješenja može žaliti, pa je izjavila žalbu i zbog toga propustila rok za pokretanje upravnog spora, ovaj rok joj teče od
dana dostavljanja rješenja kojim joj je žalba odbačena, ako stranka nije već prije toga pokrenula upravni spor."
The paragraph stands in the original law, 3/00, in force on 5 September 2000 (čl. 287); the consolidated text marks no amendment
at čl. 195, and none of the amending laws in the Assembly's register names it. -/
def procedure : Norm Claim Treatment := wrongInstruction procedureSource 20000905

/-- Zakon o upravnim sporovima čl. 17 st. 2: "Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja
podnosi tužbu." Čl. 23 st. 1 tač. 1: "Sud će rješenjem odbaciti tužbu ako utvrdi: … da je tužba podnesena neblagovremeno". No
exception for a wrong instruction; čl. 32 sends to the law on civil procedure only for what the law does not regulate. St. 3 (the
Ombudsman) is another case.
Date: adopted on 3 August 2000, after the procedure law (28 July 2000), published in the next issue (4/00) and applied from 1 April
2001 (čl. 52 st. 1 with 1/01). The day of issue 4/00 is not known, so the day of application is used. -/
def disputes : Norm Claim Treatment := claimLimit disputesSource 20010401

/-- The witness is `misled`: claim filed 50 days after the act and 10 days after the ruling that rejected the appeal. It is in time
under čl. 195 st. 7 and late under čl. 17 st. 2. The special rule is the earlier one. -/
theorem conflict : GenuineConflict procedure disputes :=
  genuine_of_later rfl rfl (by decide) (by decide) (by decide)

/-- The exact day does not matter as long as the law on administrative disputes is the later one. -/
theorem conflict_on_any_later_day {e : Nat} (h : 20000905 < e) :
    GenuineConflict procedure (claimLimit disputesSource e) :=
  genuine_of_later rfl rfl (by decide) (by decide) h

/-- Control: had both entered into force on one day and that day counted, the special rule would prevail and there would be
no defect. -/
theorem settled_if_same_day : Settled procedure (claimLimit disputesSource 20000905) :=
  settled_if_not_later rfl rfl (by decide) (Nat.le_refl _)

end BihLaw.Findings.Bih3520CrossCheck
