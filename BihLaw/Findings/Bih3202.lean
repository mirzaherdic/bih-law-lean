import BihLaw.Defeasible

/-!
# BIH-3202: the Indirect Taxation Authority fines by its own decision, anywhere in the range (ZPIO čl. 125 st. 1, 127 st. 5) vs only by an order or through the court (state Zakon o prekršajima čl. 26, 27 st. 2): no genuine conflict

Formalized in MH-2202. **Rejected.** All acts are laws of BiH:
* "ZPIO": Zakon o postupku indirektnog oporezivanja, Službeni glasnik BiH 89/05, 100/13;
* "ZU": Zakon o Upravi za indirektno oporezivanje, 89/05;
* "ZP": Zakon o prekršajima, 41/07, 18/12, 36/14, 81/15, 65/20.

**The texts.**
* ZPIO čl. 125 st. 1: 'Postupak sankcioniranja u vezi s pitanjima indirektnih poreza pokreće se po službenoj dužnosti dostavljanjem rješenja nadležnog organa
  počiniocu prekršaja.' Čl. 127 st. 5: 'Organi nadležni za izricanje sankcija su ovlaštene organizacione jedinice UIO.' Čl. 115 st. 4 tač. c: 'za teški
  prekršaj - iznos od 150% do 200% od neplaćenog iznosa.' Čl. 2 st. 2: 'U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona,
  primjenjuju se odredbe ovog zakona.'
* ZU čl. 68: 'Do potpunog usklađivanja entitetskih zakona o prekršajima sa Zakonom o prekršajima Bosne i Hercegovine, UIO će voditi prekršajni postupak na
  način reguliran posebnim zakonima.'
* ZP čl. 27 st. 2: 'Prekršajni nalog se može izdati samo u slučajevima kada odgovarajući zakon ili drugi propis određuje fiksnu novčanu kaznu, kada novčana
  kazna može biti izračunata korištenjem matematičke formule, ili kada ovlašteni organ odluči da izrekne minimalnu novčanu kaznu …' Čl. 26 st. 1: otherwise
  'podnošenjem zahtjeva za pokretanje prekršajnog postupka nadležnom sudu'.
* ZP čl. 49: '… a primjenjivat će se od dana početka primjene entitetskih zakona o prekršajima.'

**ZU čl. 68 decides.** It gives the Authority's own misdemeanour procedure an end: the alignment of the entity laws. ZP čl. 49 starts the state law with the
same entity laws. So the special procedure ends where the ZP begins, and no case falls under both (`not_genuine`). ZU and ZPIO stand in one issue of the
gazette; if ZPIO gave the power without an end, čl. 68 would say nothing.

**This is an inference, not a clause.** No provision declares the alignment complete, and the entity laws of 2006 (FBiH 31/06, RS 34/06) are not in the
corpus. What supports it:
* the laws that replaced them have the two ways of the ZP, the order with a fixed, computed or lowest fine and the request to the court (FBiH 63/14
  čl. 53, 54; RS 63/14 čl. 147, 148; so also Brčko 24/07 čl. 33, 34);
* ZP čl. 44 st. 2 and čl. 42 st. 6 (added by 65/20) count on fines for indirect tax misdemeanours, the latter on those 'izrečene rješenjem suda';
* the Authority's rulebook on controls (68/16, 84/24) čl. 35 st. 7 has its officers act by 'izdavanja prekršajnog naloga ili podnošenja zahtjeva za
  pokretanje prekršajnog postupka'.

**The reading not taken**: čl. 68 ended nothing, or the alignment was never 'potpuno'. Then the two laws collide and no rule settles it
(`conflict_if_not_ended`): ZPIO is special, earlier and has the clause of čl. 2 st. 2; the ZP is later.
-/

namespace BihLaw.Findings.Bih3202

open BihLaw

/-- A misdemeanour of a regulation of BiH, with the lowest and highest fine laid down for it in the case, in KM. -/
structure Case where
  /-- a misdemeanour of the laws on indirect taxes, not of customs (ZPIO čl. 108) -/
  indirectTax : Bool
  /-- the entity laws on misdemeanours aligned with the law of BiH apply (ZP čl. 49, ZU čl. 68) -/
  entityLawsApply : Bool
  lowest : Nat
  highest : Nat
  deriving Repr

structure Decision where
  /-- a court fixes the fine; otherwise the authorised body itself -/
  byCourt : Bool
  amount : Nat
  deriving Repr

def zpioSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := article }

def zpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

def zuSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article := "čl. 68" }

/-- ZPIO čl. 125 st. 1 and 127 st. 5 without ZU čl. 68. Condition: an indirect tax misdemeanour. Allowed: the Authority itself fixes any amount in the
range (čl. 111, 115 st. 5). `overrides`: čl. 2 st. 2. 89/05 was published on 23. 12. 2005; the day of entry into force does not change the result. -/
def authorityBare : Norm Case Decision :=
  { source := zpioSource "čl. 127 st. 5"
    enacted := 20051231
    scope := fun s => s.indirectTax = true
    overrides := fun _ => True
    deontic := .permission fun s d => d.byCourt = false ∧ s.lowest ≤ d.amount ∧ d.amount ≤ s.highest }

/-- ZU čl. 68: the Authority conducts the misdemeanour procedure by the special laws only until the entity laws are aligned. -/
def procedureEnded : Exception Case := { source := zuSource, holds := fun s => s.entityLawsApply = true }

def authority : Norm Case Decision := { authorityBare with exceptions := [procedureEnded] }

/-- ZP čl. 27 st. 2 with čl. 26 st. 1. Condition: the ZP applies (čl. 49). Compliant: a fine the body itself imposes is the lowest one (a fixed or
computed fine has the same lowest and highest amount). -/
def zp : Norm Case Decision :=
  { source := zpSource "čl. 27 st. 2"
    enacted := 20070612
    scope := fun s => s.entityLawsApply = true
    deontic := .duty fun s d => d.byCourt = false → d.amount = s.lowest }

/-- The rejection: where the ZP applies, ZU čl. 68 has ended the special procedure. -/
theorem not_genuine : ¬ GenuineConflict authority zp := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨procedureEnded, by simp [authority], h.1.2.1.1⟩) h

/-- Until then the Authority's power stood. -/
theorem authority_before_alignment : authority.applies ⟨true, false, 75000, 100000⟩ := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [authority, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h

/-! ## Control: the reading not taken -/

/-- Čl. 68 ended nothing: the special procedure goes on beside the ZP. -/
def authorityGoesOn : Norm Case Decision :=
  { authorityBare with scope := fun s => s.indirectTax = true ∧ s.entityLawsApply = true }

/-- A false return hides 50.000 KM of tax: 150 to 200 % is 75.000 to 100.000 KM. -/
def witness : Case := ⟨true, true, 75000, 100000⟩

/-- The Authority fines 90.000 KM by its own decision; the ZP leaves it 75.000 KM by an order and the court for more. -/
theorem conflict_if_not_ended : GenuineConflict authorityGoesOn zp :=
  have h : ¬ Settled authorityGoesOn zp ∧ ¬ Settled zp authorityGoesOn := unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, { witness with indirectTax := false }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨false, 90000⟩, ⟨rfl, by decide, by decide⟩, fun hd => absurd (hd rfl) (by decide)⟩, h.1, h.2⟩

end BihLaw.Findings.Bih3202
