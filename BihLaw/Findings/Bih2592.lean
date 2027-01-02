import BihLaw.Defeasible

/-!
# BIH-2592: a year of residence in Kanton Sarajevo for the allowances of civilian victims of war

Formalized in MH-3068, on the same reading as BIH-2593.

* FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (FZ) čl. 12 st. 1: 'Prava utvrđena ovim zakonom ostvaruju i koriste
  državljani Bosne i Hercegovine, sa prebivalištem na području Federacije.' St. 2: 'Zahtjev za ostvarivanje prava po ovom zakonu može podnijeti
  državljanin Bosne i Hercegovine, koji najmanje šest mjeseci ima mjesto prebivališta na području Federacije.'
* FZ čl. 11 st. 2: 'Prava iz stava (1) tačke a) do e) ovog člana ostvaruju se po ovom zakonu'; st. 3: the rights of f) to m) 'regulišu se propisima
  kantona'. Čl. 10 st. 1 a), 18, 22: the personal disability allowance from 60 % of damage. Čl. 20: requests for the status on that ground until six
  months after the law entered into force (17. 2. 2024), not where the damage comes from leftover war material after the war. Čl. 38: the municipal
  body of the residence decides.
* Kanton Sarajevo Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 7 st. 1: 'Prava po osnovu ovog
  zakona mogu ostvariti osobe koje neposredno prije podnošenja zahtjeva imaju prebivalište najmanje godinu dana u Kantonu Sarajevo (…), ukoliko ovim
  zakonom nije drugačije propisano.' St. 2: except persons with residence there on 30. 4. 1992 and the status of a returnee.

**The reading.** 'Prava po osnovu ovog zakona' are the rights KZ regulates, among them the allowances of civilian victims. For it: KZ čl. 1 regulates
'uvjeti, način i postupak ostvarivanja prava i finansiranje civilnih žrtava rata utvrđenih Federalnim zakonom i ovim zakonom'; čl. 120, 121 and 124
say who decides on, reviews and medically assesses them; čl. 170 lists 'lična invalidnina' and the other allowances; no article of KZ creates an
allowance of its own beside them. Against it:
* the words can mean only what the canton gives of its own (`no_collision_if_only_cantonal_rights`);
* KZ čl. 1 defines 'Federalni zakon' as 36/99, whose rules on civilian victims ended on 17. 8. 2023 (FZ čl. 57); read strictly, KZ does not
  reach the rights of FZ. The same control covers it. KZ kept čl. 120 to 129 and 170 when 13/25 amended it in 2025.

FZ čl. 4 lets the cantons 'utvrđuju, osiguravaju i proširuju obim prava': it lets them widen the rights, not add a condition.

**Priority.** Two legal orders and no clause by which one yields: KZ čl. 7 gives way only to 'ovim zakonom', KZ itself.
-/

namespace BihLaw.Findings.Bih2592

/-- A person who asks a municipal body in Kanton Sarajevo for the personal disability allowance. -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH (FZ čl. 12 st. 1, KZ čl. 6) -/
  citizen : Bool
  /-- residence ('prebivalište') in a municipality of Kanton Sarajevo at the request -/
  residentInCanton : Bool
  /-- full months of residence in the Federation immediately before the request -/
  monthsInFederation : Nat
  /-- full months of residence in Kanton Sarajevo immediately before the request -/
  monthsInCanton : Nat
  /-- residence in the canton on 30. 4. 1992 and the established status of a returnee (KZ čl. 7 st. 2) -/
  returneeOf1992 : Bool
  /-- a civilian when hurt, by an event of FZ čl. 10 st. 1 a) -/
  civilianHurtByWarEvent : Bool
  /-- hurt by leftover war material after the war (FZ čl. 20 st. 2) -/
  leftoverMaterial : Bool
  /-- established damage of the organism, percent -/
  damage : Nat
  /-- finally convicted of a crime named in FZ čl. 13 st. 1 -/
  convictedOfListedCrime : Bool
  /-- serving a prison sentence of six months or more (FZ čl. 14 st. 1) -/
  servingSentence : Bool
  /-- uses or can use the same right under other rules, without the choice of FZ čl. 6 st. 2 -/
  sameRightElsewhere : Bool

inductive Act where
  /-- the right is exercised: claimed and recognised on this request -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 12 st. 1 and 2 with čl. 10, 11, 18, 20, 22, 38 and 58 (quoted or named above). Conditions: a request since 1. 1. 2024, a citizen, six
months of residence in the Federation and residence in the canton, a civilian hurt by a war event with at least 60 % damage, and a request in the
time of čl. 20 unless the cause is leftover material. Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def allowance : Norm Applicant Act :=
  { source := federal "čl. 12 st. 1–2, čl. 11 st. 2"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizen = true ∧ s.residentInCanton = true ∧ 6 ≤ s.monthsInFederation ∧
      s.civilianHurtByWarEvent = true ∧ 60 ≤ s.damage ∧ (s.requested ≤ 20240217 ∨ s.leftoverMaterial = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- KZ čl. 7 st. 1 (quoted above), for a claim the article reaches (`reach`). Compliant: the right is exercised only after a year of residence in the
canton. Exception: čl. 7 st. 2. -/
def yearOfResidenceFor (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 7 st. 1"
    scope := reach
    exceptions := [ { source := cantonal "čl. 7 st. 2", holds := fun s => s.returneeOf1992 = true } ]
    deontic := .duty fun s a => a = .exercise → s.residentInCanton = true ∧ 12 ≤ s.monthsInCanton }

/-- The reading taken: the article reaches the allowances of civilian victims. -/
def yearOfResidence : Norm Applicant Act := yearOfResidenceFor fun _ => True

/-- A citizen who lived in Zenica all their life, lost a leg to a mine in 1999 (80 % damage), moved to Ilidža and asks there for the allowance eight
months later, in May 2025. -/
def witness : Applicant :=
  { requested := 20250512, citizen := true, residentInCanton := true, monthsInFederation := 500, monthsInCanton := 8, returneeOf1992 := false,
    civilianHurtByWarEvent := true, leftoverMaterial := true, damage := 80, convictedOfListedCrime := false, servingSentence := false,
    sameRightElsewhere := false }

theorem allowance_applies : allowance.applies witness := by
  refine ⟨⟨by decide, rfl, rfl, by decide, rfl, by decide, Or.inr rfl⟩, ?_⟩
  intro e h
  simp only [allowance, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- The witness has far more than six months of residence in the Federation and every other federal condition, so may claim and have the allowance; the
canton lets nobody exercise it before a year of residence there. -/
theorem conflict : GenuineConflict allowance yearOfResidence :=
  ⟨witness, ⟨allowance_applies,
      ⟨trivial, by intro e h
                   simp only [yearOfResidence, yearOfResidenceFor, List.mem_cons, List.not_mem_nil, or_false] at h
                   subst h; simp [witness]⟩,
      .exercise, rfl, fun h => absurd (h rfl).2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 7 reached only rights the canton gives of its own, or only those of 36/99, this claim would be outside it. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) :
    ¬ Collide allowance (yearOfResidenceFor fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1

/-- Control: after a year of residence in the canton nothing collides. -/
theorem no_collision_after_a_year (s : Applicant) (h : 12 ≤ s.monthsInCanton) : ¬ Collide allowance yearOfResidence s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2.1, h⟩

end BihLaw.Findings.Bih2592
