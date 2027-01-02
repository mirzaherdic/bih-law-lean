import BihLaw.Findings.Bih4326

/-!
# BIH-4327: a car or a business in the household and the permanent allowance in Zeničko-dobojski kanton

The federal norm (FZ čl. 22), the applicant and the reading of FZ čl. 19 st. 2 are in `BihLaw/Findings/Bih4326.lean`. The cantonal rule, KZ čl. 25 st. 5:
'Prava na materijalnu pomoć ne mogu ostvariti domaćinstva u kojima je jedan od članova vlasnik preduzeća ili samostalne radnje ili ima registrovanu dopunsku
djelatnost, odnosno domaćinstva u kojima su jedan ili više članova vlasnici ili posjednici automobila, osim ako im automobil služi kao ortopetsko ili drugo
pomagalo, što dokazuju Nalazom i mišljenjem Instituta.'

The bar has no regard to income. What a business brings is counted already (KZ čl. 24 st. 1 a), and a car is no income. It cannot be read as a rule on
proving income, since it leaves no room for proof to the contrary: the one exception is a car that serves as an aid. 'Odnosno' joins two kinds of
households here, each introduced by its own 'domaćinstva u kojima', so either is enough.
-/

namespace BihLaw.Findings.Bih4327

open BihLaw
open BihLaw.Findings.Bih4326 (Applicant Act allowance allowanceWith allowance_applies cantonal donor)

/-- The bar of KZ čl. 25 st. 5 without its exception. -/
def Barred (s : Applicant) : Prop := s.business = true ∨ s.car = true

/-- The exception 'osim ako im automobil služi kao ortopetsko ili drugo pomagalo': it speaks of the car only, so a business beside it still bars. -/
def Aid (s : Applicant) : Prop := s.carIsAid = true ∧ s.business = false

/-- KZ čl. 25 st. 5 (quoted above). Conditions encoded: a member has a business of the kinds named, or owns or holds a car. Compliant: the right is not
exercised. -/
def noCarOrBusiness : Norm Applicant Act :=
  { source := cantonal "čl. 25 st. 5"
    scope := Barred
    exceptions := [{ source := cantonal "čl. 25 st. 5", holds := Aid }]
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness: a married couple, both over 65 and citizens, resident in Zenica, without income, where 260 KM are regarded as enough for two, without relatives
able to maintain them, who own an old car that is no aid. -/
def couple : Applicant :=
  { donor with income := 0, enough := 26000, members := 2, soldOrGaveAway := false, disposalValue := 0, monthsSince := 0, car := true }

/-- The federal conditions are met, so the federal law gives the right; the canton bars it because of the car. -/
theorem conflict : GenuineConflict allowance noCarOrBusiness :=
  ⟨couple, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl,
      ⟨.inr rfl, by intro e h; cases List.mem_singleton.1 h; exact fun h => Bool.noConfusion h.1⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Second witness: a person of 70 without a car, in one household with a nephew ('nećak'), not obliged by law to maintain them, whose registered shop brings
nothing. -/
def withNephew : Applicant := { couple with car := false, business := true }

/-- The half of the bar on a company, a shop or a secondary activity collides too. -/
theorem conflict_business : GenuineConflict allowance noCarOrBusiness :=
  ⟨withNephew, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl,
      ⟨.inl rfl, by intro e h; cases List.mem_singleton.1 h; exact fun h => Bool.noConfusion h.1⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if FZ čl. 22 were only a minimum to which the canton's condition is added, nothing would collide. -/
theorem no_collision_if_minimum (s : Applicant) : ¬ Collide (allowanceWith fun s => Barred s → Aid s) noCarOrBusiness s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.Mem.head _) (ha.1.2 hb.1)

/-- Control: a car that serves as an aid, in a household without a business, bars nothing. -/
theorem no_collision_if_aid (s : Applicant) (h : Aid s) : ¬ Collide allowance noCarOrBusiness s :=
  fun ⟨_, hb, _⟩ => hb.2 _ (List.Mem.head _) h

end BihLaw.Findings.Bih4327
