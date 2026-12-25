import BihLaw.Defeasible

/-!
# BIH-1512, cross-check (MH-1417)

Second formalization, written without reading `BihLaw.Findings.Bih1512` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1417 and the
texts in `corpus/`.

**Canton**, čl. 177 st. 4 (12/25): "Novčanom kaznom od 2.000,00 KM do 15.000,00 KM kaznit će se za prekršaj pravna osoba ako: a) ne podnosi redovita izvješća o obavljenom inspekcijskom nadzoru
Županijskoj upravi (članak 173. stavak (1)); …". Čl. 173 st. 1: "Gradska i općinska inspekcijska tijela dužna su Županijskoj upravi podnositi mjesečna izvješća o obavljanju inspekcijskog
nadzora u provođenju županijskih zakona."

**Who the 'pravna osoba' is.** The duty of čl. 173 binds only city and municipal inspection bodies. Čl. 2 tač. i: "inspekcijsko tijelo-Županijska uprava i jedinica lokalne samouprave unutar
koje su organizirane pojedine inspekcije". The body is thus the city or municipality itself, a legal person (Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke čl. 4: "Jedinica lokalne samouprave
ima svojstvo pravne osobe"; the federal Zakon o principima lokalne samouprave čl. 6 says the same). No other legal person owes the reports. Items b and c (special reports, plans) punish the same person;
item a is formalized, as cited.

**Federation**, Zakon o prekršajima čl. 10: "Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice." No exception. The law governs cantonal misdemeanours too (čl. 1;
čl. 12 st. 1; čl. 15 st. 1). Čl. 21 st. 1 allows a sanction only on a 'person responsible for the misdemeanour', so no sanction is compatible with čl. 10. The responsible person in the municipality
(canton čl. 177 st. 5) is another person and stays punishable; it is not modelled.

**Čl. 113 st. 2**: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon." It tells which norm to apply; across legal orders that is a cantonal law outside
the federal limits, a finding and no settled pair (`docs/method/conflicts.md`). It is recorded in `overrides`, which works only within one legal order.
-/

namespace BihLaw.Findings.Bih1512CrossCheck

open BihLaw

/-- The cantonal inspection law, 4/09 with 12/25 applied. -/
def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

/-- The federal misdemeanour law, in the version read. -/
def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- The regular monthly report owed to the cantonal inspection administration, in a misdemeanour case against a legal person. -/
structure Situation where
  /-- the legal person is a city or municipality of the canton -/
  cityOrMunicipality : Bool
  /-- inspections are organised within it (canton čl. 2 tač. i) -/
  inspectionsOrganised : Bool
  /-- they carry out cantonal laws, on which the report is owed (canton čl. 173 st. 1) -/
  carriesOutCantonalLaws : Bool
  reportSubmitted : Bool
  /-- the omission is unlawful and culpable and the case not time-barred (federal čl. 2 st. 2 and 3, čl. 50) -/
  punishable : Bool
  deriving Repr, DecidableEq

/-- The outcome for the legal person. -/
inductive Outcome where
  | notLiable
  /-- held liable for the misdemeanour with this fine, in fening (also when set in a conditional sentence) -/
  | fined (fening : Nat)
  deriving Repr, DecidableEq

/-- Canton čl. 177 st. 4 tač. a with čl. 173 st. 1 and čl. 2 tač. i: the city or municipality that does not submit its regular reports is fined 2.000,00 to 15.000,00 KM. -/
def cantonal : Norm Situation Outcome :=
  { source := zzh "čl. 177 st. 4 tač. a"
    enacted := 20250611
    scope := fun s => s.cityOrMunicipality = true ∧ s.inspectionsOrganised = true ∧ s.carriesOutCantonalLaws = true ∧
      s.reportSubmitted = false ∧ s.punishable = true
    deontic := .duty fun _ c => ∃ f, c = .fined f ∧ 200000 ≤ f ∧ f ≤ 1500000 }

/-- Federal čl. 10: a city or municipality is not liable for a misdemeanour. Čl. 113 st. 2 as `overrides`. -/
def federal : Norm Situation Outcome :=
  { source := zop "čl. 10"
    enacted := 20140814
    scope := fun s => s.cityOrMunicipality = true
    overrides := fun src => src.rank = .law
    deontic := .duty fun _ c => c = .notLiable }

/-- A municipality of the canton whose inspection carries out cantonal laws has negligently submitted no monthly report. -/
def witness : Situation :=
  { cityOrMunicipality := true, inspectionsOrganised := true, carriesOutCantonalLaws := true, reportSubmitted := false, punishable := true }

/-- In the witness the municipality must be fined and cannot be held liable. The legal orders differ and neither article gives way. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, by simp [cantonal]⟩, ⟨rfl, by simp [federal]⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  rintro c ⟨⟨f, hf, _⟩, hn⟩
  exact Outcome.noConfusion (hf.symm.trans hn)

/-- The cantonal rule has no lawful case: wherever it governs, the federal article forbids what it orders. -/
theorem always_collides (s : Situation) (h : cantonal.applies s) : Collide cantonal federal s := by
  refine ⟨h, ⟨h.1.1, by simp [federal]⟩, ?_⟩
  rintro c ⟨⟨f, hf, _⟩, hn⟩
  exact Outcome.noConfusion (hf.symm.trans hn)

end BihLaw.Findings.Bih1512CrossCheck
