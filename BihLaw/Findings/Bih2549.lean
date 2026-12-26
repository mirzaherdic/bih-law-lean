import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2549: a company found with one worker who has no contract and is not registered for insurance, first offence: 3.000 to 30.000 KM (FBiH Zakon o Poreznoj upravi čl. 94b st. 1 with čl. 66 st. 7) vs 500 to 2.000 KM (FBiH Zakon o radu čl. 170 st. 1)

Formalized in MH-1894.

**"ZPU"**: Zakon o Poreznoj upravi Federacije Bosne i Hercegovine, Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22.
* čl. 94b st. 1: 'Pravno lice kod kojeg se utvrde nezakonitosti iz člana 66. Zakona, bit će kažnjeno novčanom kaznom u iznosu od 3.000,00 KM do 30.000,00 KM.'
* čl. 66 st. 7: 'Ako prilikom kontrole zaposlenik Porezne uprave otkrije da porezni obveznik posluje nezakonito, … Nezakonito poslovanje u smislu ovog zakona uključuje poslovanje
  bez dozvole, neprijavljivanje zaposlenika, …'
  Both are text of 40/10 (čl. 45 and 32; in force 22. 7. 2010, as in BIH-1850); 27/12 čl. 14 only added the responsible person as st. 2.
* čl. 2 st. 1: 'Ukoliko su odredbe ovog zakona kojima se reguliraju … administrativne kazne za porezne prekršaje, … drugačije uređene drugim zakonima u Federaciji, tada će odredbe
  ovog zakona imati prioritet nad drugim odredbama u navedenim oblastima.' St. 2 excepts three named laws and one decision, not the Zakon o radu.
* čl. 80 st. 1: 'Porezni prekršaj je zakonom ili podzakonskim aktima utvrđena radnja lica koje je prouzrokovalo povredu poreznih propisa …'; čl. 1 st. 1 counts the law on the unified system of
  contributions among the laws the ZPU serves. St. 3: 'Licu se za svaki počinjeni prekršaj izriče samo jedna kazna.'

**"ZR"**: Zakon o radu, Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24 (26/16 in force 14. 4. 2016; čl. 170 never amended).
* čl. 170 st. 1: 'Pojedinačnom novčanom kaznom od 500,00 KM do 2.000,00 KM kaznit će se za prekršaj poslodavac- pravno lice, za svakog radnika sa kojim ne zaključi ugovor o radu i ne izvrši
  prijavu na obavezno osiguranje, a u ponovljenom prekršaju novčanom kaznom od 5.000,00 KM do 10.000, 00 KM (član 4.).'
* čl. 4 st. 2: the employer registers the worker 'u skladu sa zakonom'.

**One misdemeanour or two.** Both laws are of one legislator, so the test of `docs/method/conflicts.md` ("Two fine ranges for one act") is whether they punish the breach of the same rule. They do: the duty to register
the worker. ZR čl. 4 st. 2 has no content of its own ('u skladu sa zakonom') and points to the law the ZPU enforces. That ZR čl. 170 also asks for the missing contract makes its
offence narrower, not another one. So both ranges bound the one fine. The other view, a tax offence and a labour offence side by side (Zakon o prekršajima čl. 24), has something for it, because the ZR
also punishes the missing contract; then each range bounds its own fine and nothing collides (`no_conflict_if_two`).

**When the ranges fail to meet** (`collide_iff`; fines for each worker added up, one fine under the ZPU for one control). First offence: with one worker (at most 2.000 against at least 3.000 KM), and
with more than sixty (over 30.000 KM). A repeated offence with one worker collides with nothing (`no_collision_repeated`).

**Priority.** *Express* points to the ZPU (čl. 2 st. 1, a clause of 33/02 on fines for tax offences; the later amendments left these words alone). *Posterior* points to the ZR. *Specialis* points to neither: the ZPU also covers a
worker who has a contract and is not registered, the ZR also what a labour inspector finds; without the last condition it would point to the ZR, where *posterior* points already. Opposite
ways, as in BIH-0568 and BIH-1850. If the clause of the earlier law did not bind the later legislator, the ZR would prevail (`settled_if_clause_not_prospective`).
-/

namespace BihLaw.Findings.Bih2549

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- What was found at an employer. -/
structure Inspection where
  /-- the employer is a legal person -/
  legalPerson : Bool
  /-- found by the Tax Administration in a control (ZPU čl. 66 st. 7) -/
  taxControl : Bool
  /-- persons working with neither a contract nor a registration -/
  undeclared : Nat
  /-- persons working under a contract and not registered -/
  contractOnly : Nat
  /-- a repeated offence (ZR čl. 170 st. 1) -/
  repeated : Bool
  deriving Repr

def zpuAct : String := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine"

def zrAct : String := "Zakon o radu"

/-- The acts ZPU čl. 2 st. 2 takes out of the priority of st. 1. -/
def exceptedActs : List String :=
  ["Zakon o naplati i djelimičnom otpisu dugovanja sportskim kolektivima",
   "Zakon o visini stope zatezne kamate na javne prihode",
   "Zakon o finansijskoj konsolidaciji privrednih društava u Federaciji Bosne i Hercegovine",
   "Odluka o uslovima raspolaganja obveznicama Federacije Bosne i Hercegovine na osnovu ratnih potraživanja pravnih lica"]

/-- ZPU čl. 94b st. 1 with čl. 66 st. 7 (quoted above). Conditions: a legal person at which a tax control finds workers not registered. Compliant: a fine of 3.000 to 30.000 KM.
`overrides`: čl. 2 st. 1 with st. 2. -/
def tax : Norm Inspection Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := zpuAct,
        gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article := "čl. 94b st. 1" }
    enacted := 20100722
    scope := fun s => s.legalPerson = true ∧ s.taxControl = true ∧ 0 < s.undeclared + s.contractOnly
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ zpuAct ∧ src.act ∉ exceptedActs
    deontic := within (fun _ => km 3000) (fun _ => km 30000) }

/-- The least fine per worker under ZR čl. 170 st. 1, in KM. -/
def least (s : Inspection) : Nat := if s.repeated then 5000 else 500

/-- The highest fine per worker under ZR čl. 170 st. 1, in KM. -/
def highest (s : Inspection) : Nat := if s.repeated then 10000 else 2000

/-- ZR čl. 170 st. 1 (quoted above). Conditions: an employer that is a legal person, workers with no contract and no registration. Compliant: for each of them 500 to 2.000 KM, for a repeated offence
5.000 to 10.000 KM, added up. -/
def labour : Norm Inspection Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := zrAct,
        gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := "čl. 170 st. 1" }
    enacted := 20160414
    scope := fun s => s.legalPerson = true ∧ 0 < s.undeclared
    deontic := within (fun s => km (least s * s.undeclared)) (fun s => km (highest s * s.undeclared)) }

/-- A tax control finds one person working without a contract and without registration, the company's first offence. -/
def oneWorker : Inspection := { legalPerson := true, taxControl := true, undeclared := 1, contractOnly := 0, repeated := false }

/-- Where both govern, the ranges fail to meet exactly when the labour fines add up to less than 3.000 KM at most or to more than 30.000 KM at least. -/
theorem collide_iff (s : Inspection) (hl : s.legalPerson = true) (ht : s.taxControl = true) (hu : 0 < s.undeclared) :
    Collide tax labour s ↔ highest s * s.undeclared < 3000 ∨ 30000 < least s * s.undeclared := by
  have hle : least s * s.undeclared ≤ highest s * s.undeclared := by
    apply Nat.mul_le_mul_right
    unfold least highest
    split <;> decide
  have hc : Deontic.Clash tax.deontic labour.deontic s ↔ highest s * s.undeclared < 3000 ∨ 30000 < least s * s.undeclared := by
    refine (clash_within_iff _ _ _ _ s).trans ?_
    simp only [Qty.lt_def, km]
    omega
  constructor
  · exact fun h => hc.1 h.2.2
  · exact fun h => ⟨Norm.applies_of_no_exceptions rfl ⟨hl, ht, by omega⟩, Norm.applies_of_no_exceptions rfl ⟨hl, hu⟩, hc.2 h⟩

/-- First offence: with one worker, or with more than sixty. -/
theorem collide_first_offence (s : Inspection) (hl : s.legalPerson = true) (ht : s.taxControl = true) (hu : 0 < s.undeclared)
    (hr : s.repeated = false) : Collide tax labour s ↔ s.undeclared = 1 ∨ 60 < s.undeclared := by
  rw [collide_iff s hl ht hu]
  simp only [least, highest, hr]
  simp
  omega

/-- The clause of ZPU čl. 2 st. 1 points to the ZPU. -/
theorem express_tax : PrevailsBy .express tax labour := by
  refine Or.inr ⟨⟨rfl, rfl, ?_, ?_⟩, rfl, rfl⟩
  · show zrAct ≠ zpuAct
    decide
  · show zrAct ∉ exceptedActs
    decide

/-- *Lex posterior* points to the ZR. -/
theorem later_labour : PrevailsBy .posterior labour tax := by
  refine ⟨rfl, rfl, ?_, by decide, by decide⟩
  show zrAct ≠ zpuAct
  decide

theorem unsettled : ¬ Settled tax labour ∧ ¬ Settled labour tax :=
  ⟨fun h => h.2 .posterior later_labour, fun h => h.2 .express express_tax⟩

/-- The witness in words: a tax control finds one person working for a company without an employment contract and without registration for insurance, the company's first offence. ZPU čl. 94b st. 1 asks for a
fine of at least 3.000 KM; ZR čl. 170 st. 1 allows at most 2.000 KM for that worker. No amount honours both. -/
theorem conflict : GenuineConflict tax labour :=
  ⟨oneWorker, (collide_first_offence oneWorker rfl rfl (by decide) rfl).2 (Or.inl rfl), unsettled⟩

/-- Control: a repeated offence with one worker (5.000 to 10.000 KM) lies within the range of the ZPU. -/
theorem no_collision_repeated (s : Inspection) (hl : s.legalPerson = true) (ht : s.taxControl = true) (hu : s.undeclared = 1)
    (hr : s.repeated = true) : ¬ Collide tax labour s := by
  rw [collide_iff s hl ht (by omega)]
  simp [least, highest, hr, hu]

/-- Neither is the narrower: a worker with a contract who is not registered; what a labour inspector finds. -/
theorem not_special : ¬ MoreSpecific tax labour ∧ ¬ MoreSpecific labour tax :=
  ⟨not_moreSpecific_of (t := { oneWorker with undeclared := 0, contractOnly := 1 }) ⟨rfl, rfl, by decide⟩ (fun h => Nat.lt_irrefl 0 h.2),
    not_moreSpecific_of (t := { oneWorker with taxControl := false }) ⟨rfl, by decide⟩ (fun h => Bool.false_ne_true h.2.1)⟩

/-! ## Readings not taken -/

/-- The clause of ZPU čl. 2 st. 1 not binding the later legislator. -/
def taxNoClause : Norm Inspection Fine := { tax with overrides := fun _ => False }

theorem settled_if_clause_not_prospective : Settled labour taxNoClause := by
  refine ⟨⟨.posterior, rfl, later_labour⟩, ?_⟩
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
    · exact absurd h.2 (by simp [Rank.Above, taxNoClause, tax, labour])
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- Two misdemeanours: a fine fixed for each (Zakon o prekršajima čl. 24 st. 1). -/
structure TwoFines where
  forTax : Fine
  forLabour : Fine

/-- A norm on one fine as a norm on one of the two. -/
def onOne (n : Norm Inspection Fine) (lo hi : Inspection → Fine) (pick : TwoFines → Fine) : Norm Inspection TwoFines :=
  { source := n.source, enacted := n.enacted, scope := n.scope, exceptions := [], overrides := n.overrides
    deontic := .duty fun s c => lo s ≤ pick c ∧ pick c ≤ hi s }

/-- If they are two misdemeanours, each range bounds its own fine and nothing collides. -/
theorem no_conflict_if_two :
    ¬ GenuineConflict (onOne tax (fun _ => km 3000) (fun _ => km 30000) TwoFines.forTax)
      (onOne labour (fun s => km (least s * s.undeclared)) (fun s => km (highest s * s.undeclared)) TwoFines.forLabour) := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  refine h ⟨km 3000, km (least s * s.undeclared)⟩ ⟨⟨(by decide : 3000 * 100 ≤ 3000 * 100), (by decide : 3000 * 100 ≤ 30000 * 100)⟩, Nat.le_refl _, ?_⟩
  have hle : least s * s.undeclared ≤ highest s * s.undeclared := by
    apply Nat.mul_le_mul_right
    unfold least highest
    split <;> decide
  show least s * s.undeclared * 100 + 0 ≤ highest s * s.undeclared * 100 + 0
  omega

end BihLaw.Findings.Bih2549
