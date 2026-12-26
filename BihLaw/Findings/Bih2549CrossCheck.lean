import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2549, cross-check: a legal person with one worker without a contract and without registration, first offence: 3.000–30.000 KM vs 500–2.000 KM

Second formalization (MH-2300), written from the claim and the articles in `corpus/` only.

* Zakon o Poreznoj upravi (ZPU) čl. 94b st. 1 (inserted by 40/10, in force 22. 7. 2010, amounts unchanged since): 'Pravno lice kod kojeg se utvrde
  nezakonitosti iz člana 66. Zakona, bit će kažnjeno novčanom kaznom u iznosu od 3.000,00 KM do 30.000,00 KM.' Čl. 66 st. 7: 'Ako prilikom kontrole zaposlenik
  Porezne uprave otkrije da porezni obveznik posluje nezakonito … Nezakonito poslovanje u smislu ovog zakona uključuje poslovanje bez dozvole,
  neprijavljivanje zaposlenika, …'.
* Zakon o radu (ZR, 26/16, in force 14. 4. 2016) čl. 170 st. 1: 'Pojedinačnom novčanom kaznom od 500,00 KM do 2.000,00 KM kaznit će se za prekršaj
  poslodavac- pravno lice, za svakog radnika sa kojim ne zaključi ugovor o radu i ne izvrši prijavu na obavezno osiguranje, a u ponovljenom prekršaju
  novčanom kaznom od 5.000,00 KM do 10.000, 00 KM (član 4.).'

**The worker.** Without a written contract, whoever works for pay is deemed employed (ZR čl. 24 st. 3), so the person is a 'zaposlenik' to be registered.

**One misdemeanour.** Both provisions punish the same omission of the same employer towards the same worker: the registration owed under ZR čl. 4
st. 2 'u skladu sa zakonom'. ZR čl. 170 adds that there is no contract; the ZPU adds nothing its own. So the one fine is bound by both ranges, and Zakon o
prekršajima čl. 24 has nothing to join. That the missing contract makes it a second misdemeanour is the reading not taken (`no_collision_if_two`).

**Priority.** The ZR is later. ZPU čl. 2 st. 1 gives its provisions on 'inspekcijski nadzor' and 'administrativne kazne za porezne prekršaje' 'prioritet nad
drugim odredbama' where other laws of the Federation regulate them otherwise; čl. 94b punishes what the inspection of čl. 66 finds. An earlier law with a
clause and a later one without: the rules point opposite ways. If the clause did not reach this fine, the ZR would prevail
(`settled_if_clause_does_not_reach`).

**ZR čl. 1.** 'Ovim zakonom uređuje se zaključivanje ugovora o radu, … i druga pitanja iz radnog odnosa, ako drugim zakonom ili međunarodnim ugovorom nije
drugačije određeno.' The clause speaks of the matters of the employment relationship. The fine is a matter between the employer and
the public authority and is not in the list, so the clause is read here as not reaching čl. 170. The text does not exclude the other reading; on it the ZR
itself leaves the case to the ZPU and nothing collides (`no_conflict_if_labour_law_gives_way`). 
*Added after the comparison (MH-2300):* `conflict_if_labour_law_yields`. The first module does not mention ZR čl. 1. Written as a `yields` clause, the form
`docs/method/formalizing.md` gives such words and BIH-1849 used, it points to the ZPU while the later date still points to the ZR, so the pair stays unsettled. Only the
stronger reading, an exception of čl. 170, removes the collision. The norms, `conflict` and the other theorems are as committed blind.
-/

namespace BihLaw.Findings.Bih2549CrossCheck

open BihLaw BihLaw.Patterns

/-- A legal or natural person whose conduct towards its workers is judged as a misdemeanour. -/
structure Case where
  legalPerson : Bool
  /-- 'porezni obveznik' (ZPU čl. 66 st. 7, čl. 3) -/
  taxpayer : Bool
  /-- 'prilikom kontrole zaposlenik Porezne uprave otkrije' (ZPU čl. 66 st. 7) -/
  foundInTaxControl : Bool
  /-- workers with no contract and no registration for insurance -/
  noContractNoRegistration : Nat
  /-- workers with a contract and no registration -/
  contractNoRegistration : Nat
  /-- another illegality of ZPU čl. 66 st. 7 -/
  otherIllegality : Bool
  /-- 'u ponovljenom prekršaju' (ZR čl. 170 st. 1) -/
  repeated : Bool
  /-- mitigation under Zakon o prekršajima čl. 19: below the range, not below 500 KM for a legal person (čl. 22 st. 4) -/
  mitigated : Bool
  deriving DecidableEq, Repr

def zpuSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article := "čl. 94b st. 1" }

def zrSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := "čl. 170 st. 1" }

/-- ZPU čl. 94b st. 1 with čl. 66 st. 7 (quoted above). Conditions: a legal person, a taxpayer, found in a control of the Tax Administration with an
illegality of čl. 66. Compliant: one fine of 3.000 to 30.000 KM. Clause: čl. 2 st. 1. -/
def taxFine : Norm Case (Qty .fening) :=
  { source := zpuSource
    enacted := 20100722
    scope := fun s => s.legalPerson = true ∧ s.taxpayer = true ∧ s.foundInTaxControl = true ∧
      (0 < s.noContractNoRegistration + s.contractNoRegistration ∨ s.otherIllegality = true)
    overrides := fun src => src.jurisdiction = .fbih ∧ src.act ≠ "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"
    deontic := within (fun s => if s.mitigated then km 500 else km 3000) (fun _ => km 30000) }

/-- ZR čl. 170 st. 1 (quoted above). Conditions: an employer that is a legal person; at least one worker with neither contract nor registration.
Compliant: for each such worker 500 to 2.000 KM, repeated 5.000 to 10.000 KM. -/
def labourFine : Norm Case (Qty .fening) :=
  { source := zrSource
    enacted := 20160414
    scope := fun s => s.legalPerson = true ∧ 0 < s.noContractNoRegistration
    deontic := within
      (fun s => km (s.noContractNoRegistration * (if s.repeated = true ∧ s.mitigated = false then 5000 else 500)))
      (fun s => km (s.noContractNoRegistration * (if s.repeated then 10000 else 2000))) }

/-- A company in which a tax inspector finds one worker with neither contract nor registration; first offence, no mitigation. -/
def witness : Case :=
  { legalPerson := true, taxpayer := true, foundInTaxControl := true, noContractNoRegistration := 1, contractNoRegistration := 0,
    otherIllegality := false, repeated := false, mitigated := false }

theorem later_labour_law : PrevailsBy .posterior labourFine taxFine :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem clause_for_tax_law : PrevailsBy .express taxFine labourFine :=
  Or.inr ⟨⟨rfl, by decide⟩, rfl, rfl⟩

theorem unsettled : ¬ Settled taxFine labourFine ∧ ¬ Settled labourFine taxFine :=
  ⟨fun h => h.2 .posterior later_labour_law, fun h => h.2 .express clause_for_tax_law⟩

/-- The witness in words: the Tax Administration finds one worker with neither contract nor registration at a company, for the first time and
without mitigating circumstances. ZPU čl. 94b asks for at least 3.000 KM, ZR čl. 170 for at most 2.000 KM. -/
theorem conflict : GenuineConflict taxFine labourFine :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [taxFine, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [labourFine, witness]),
      by
        intro x hx
        have h1 : 300000 ≤ x.val := by simpa [witness, km] using hx.1.1
        have h2 : x.val ≤ 200000 := by simpa [witness, km] using hx.2.2
        omega⟩,
    unsettled⟩

/-- Neither norm is the narrower: a labour inspector may find the worker, and a company may be found without a licence. -/
theorem not_special : ¬ MoreSpecific taxFine labourFine ∧ ¬ MoreSpecific labourFine taxFine :=
  ⟨not_moreSpecific_of (t := { witness with noContractNoRegistration := 0, otherIllegality := true })
      (by simp [taxFine, witness]) (by simp [labourFine, witness]),
    not_moreSpecific_of (t := { witness with foundInTaxControl := false }) (by simp [labourFine, witness]) (by simp [taxFine, witness])⟩

/-- Control: for a repeated offence with one worker a fine of 5.000 KM honours both. -/
theorem no_clash_if_repeated : ¬ Deontic.Clash taxFine.deontic labourFine.deontic { witness with repeated := true } :=
  fun h => h (km 5000) (by simp [witness, km])

/-- Control: for two workers a fine of 3.000 KM honours both. -/
theorem no_clash_for_two_workers :
    ¬ Deontic.Clash taxFine.deontic labourFine.deontic { witness with noContractNoRegistration := 2 } :=
  fun h => h (km 3000) (by simp [witness, km])

/-- Control: with mitigation a fine of 1.000 KM honours both. -/
theorem no_clash_if_mitigated : ¬ Deontic.Clash taxFine.deontic labourFine.deontic { witness with mitigated := true } :=
  fun h => h (km 1000) (by simp [witness, km])

/-- Without the clause of ZPU čl. 2 st. 1 the later labour law prevails and the collision is no defect. -/
theorem settled_if_clause_does_not_reach : Settled labourFine { taxFine with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, later_labour_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- ZR čl. 1 read as reaching the fines: where the ZPU fines the case, the ZR gives way. -/
def anotherLaw : Exception Case := { source := { zrSource with article := "čl. 1" }, holds := taxFine.scope }

/-- On that reading nothing collides. -/
theorem no_conflict_if_labour_law_gives_way : ¬ GenuineConflict taxFine { labourFine with exceptions := [anotherLaw] } := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨anotherLaw, by simp, h.1.1.1⟩) h

/-- ZR čl. 1 as a `yields` clause (added after the comparison): express points to the ZPU, posterior to the ZR, and the conflict stays genuine. -/
theorem conflict_if_labour_law_yields :
    GenuineConflict taxFine { labourFine with yields := fun src => src.act = zpuSource.act } := by
  obtain ⟨s, hc, _⟩ := conflict
  exact ⟨s, hc, fun h => h.2 .posterior later_labour_law, fun h => h.2 .express (Or.inl rfl)⟩

/-- The fines were there two misdemeanours: the first for the missing registration, the second for the missing contract. -/
structure TwoFines where
  tax : Qty .fening
  labour : Qty .fening

/-- On the reading not taken each range bounds its own fine, and in the witness situation both can be honoured. -/
theorem no_collision_if_two :
    ∃ c : TwoFines, (km 3000 ≤ c.tax ∧ c.tax ≤ km 30000) ∧ (km 500 ≤ c.labour ∧ c.labour ≤ km 2000) :=
  ⟨⟨km 3000, km 500⟩, by simp [km]⟩

end BihLaw.Findings.Bih2549CrossCheck
