import BihLaw.Defeasible

/-!
# BIH-4349: a civilian with 20 % to 59 % of war damage in Srednjobosanski kanton

Formalized in MH-3773.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024 (čl. 58).
* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).

* FZ čl. 10 st. 1: 'Status civilne žrtve rata priznaje se: a) osobi kod koje je nastupilo oštećenje organizma ili značajno narušavanje zdravlja, od
  minimalno 20% tjelesnog oštećenja usljed ratnih događaja (…) i eksplozije zaostalog ratnog materijala nakon završetka rata, pod uslovom da je u
  momentu stradanja bila civil'. Čl. 11 st. 1: 'Civilne žrtve rata ostvaruju sljedeća prava: … j) prioritetno zapošljavanje'. Čl. 18 asks 60 % only for
  the cash benefits. Čl. 11 st. 3: 'Prava iz stava (1) tačke f) do m) ovog člana regulišu se propisima kantona i finansiraju iz kantonalnih budžeta.'
* FZ čl. 12 st. 1, 2 (citizens, six months of residence in the Federation), čl. 20 (requests on the ground of damage until 17. 2. 2024, not for leftover
  war material), čl. 6 st. 1, 13 st. 1, 14 st. 1 (who has no rights).
* SZ čl. 103 st. 1: 'Civilna žrtva rata, u smislu ovoga zakona, je lice kod kojeg je nastupilo tjelesno oštećenje od najmanje 60% (…) zbog rane,
  povrede i ozljede dobivene: … 3. od eksplozije zaostalog ratnog materijala nakon završetka rata'; st. 2: the same percentage for an illness.
  Čl. 107 tač. 8: 'Civilne žrtve rata, prema ovom zakonu, imaju pravo: … na prvenstvo pri zapošljavanju'; čl. 120: 'Prvenstvo pri zapošljavanju
  imaju civilne žrtve rata pod uvjetima i na način predviđen propisima iz oblasti posredovanja u zapošljavanju …'.

**What collides** is the priority in employment, a right of j), not the word 'status': čl. 103 defines 'u smislu ovoga zakona' and says nothing of the
status under FZ. For j) FZ has no procedure of its own but sends to the canton's rules (čl. 11 st. 3), and the canton's rule gives the priority to
victims as čl. 103 defines them. So the reading by which SZ speaks only of rights of its own, the main doubt of BIH-4354 to 4356 and 4364, is weak here.

**Two readings not taken**, each a control:
* The canton may set the degree of damage when it 'regulates' the rights f) to m) (`no_collision_if_canton_sets_degree`). Against it: čl. 11 st. 1 gives
  them to 'civilne žrtve rata', whom čl. 10 defines; the canton widens the rights (čl. 4); where FZ wants 60 %, it says so (čl. 18).
* The 60 % do not reach the priority (`no_collision_if_degree_not_asked`). For it: SZ čl. 133 st. 2 calls 'civilne žrtve rata' also those 'kojima nije
  priznato svojstvo invalida' for want of the percentage. Against it: čl. 103 st. 1 puts the percentage into the definition of the victim itself.

**Priority.** Two legal orders and no clause by which one yields. The federal law is the one to apply; that does not settle the pair.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced čl. 103 or 107. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4349

/-- A person who claims priority in employment as a civilian victim of war. -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH (FZ čl. 12 st. 1; SZ čl. 106 st. 1) -/
  citizen : Bool
  /-- residence ('prebivalište') in a municipality of the canton at the request (SZ čl. 106 st. 1, 165) -/
  residentInCanton : Bool
  /-- full months of residence in the Federation before the request (FZ čl. 12 st. 2) -/
  monthsInFederation : Nat
  /-- a civilian when hurt, by an event of FZ čl. 10 st. 1 a) that SZ čl. 103 st. 1 names too -/
  civilianHurtByWarEvent : Bool
  /-- hurt by leftover war material after the war (FZ čl. 20 st. 2; SZ čl. 103 st. 1 tač. 3) -/
  leftoverMaterial : Bool
  /-- established damage of the body, percent -/
  damage : Nat
  /-- finally convicted of a crime named in FZ čl. 13 st. 1 -/
  convictedOfListedCrime : Bool
  /-- serving a prison sentence of six months or more (FZ čl. 14 st. 1) -/
  servingSentence : Bool
  /-- uses or can use the same right under other rules (FZ čl. 6 st. 1), without the choice of st. 2 -/
  sameRightElsewhere : Bool

inductive Act where
  /-- the right is exercised: claimed and recognised on this request -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 10 st. 1 a), 11 st. 1 j) with čl. 12, 20, 38 and 58 (quoted or named above). Conditions: a request since 1. 1. 2024, a citizen, six months of
residence in the Federation and residence in the canton, a civilian hurt by a war event with at least 20 % damage, and a request in the time of čl. 20
unless the cause is leftover material. Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def priorityInEmployment : Norm Applicant Act :=
  { source := federal "čl. 10 st. 1 tač. a, čl. 11 st. 1 tač. j"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizen = true ∧ s.residentInCanton = true ∧ 6 ≤ s.monthsInFederation ∧
      s.civilianHurtByWarEvent = true ∧ 20 ≤ s.damage ∧ (s.requested ≤ 20240217 ∨ s.leftoverMaterial = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- SZ čl. 103 st. 1 with čl. 107 tač. 8 and 120 (quoted above), for a claim the definition reaches (`reach`). Compliant: the priority is exercised only
by a person with at least 60 % damage from such an event. -/
def victimFrom60For (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 103 st. 1, čl. 107 tač. 8"
    scope := reach
    deontic := .duty fun s a => a = .exercise → s.civilianHurtByWarEvent = true ∧ 60 ≤ s.damage }

/-- The reading taken: the definition governs the priority in employment. -/
def victimFrom60 : Norm Applicant Act := victimFrom60For fun _ => True

/-- A resident of Travnik hurt by a leftover mine in 2001, with damage of `d` percent, who claims in May 2025. -/
def witness (d : Nat) : Applicant :=
  { requested := 20250512, citizen := true, residentInCanton := true, monthsInFederation := 500, civilianHurtByWarEvent := true,
    leftoverMaterial := true, damage := d, convictedOfListedCrime := false, servingSentence := false, sameRightElsewhere := false }

/-- At every degree from 20 % to 59 % the federal law gives the priority and the canton's keeps it to victims from 60 %. -/
theorem conflict_at (d : Nat) (h20 : 20 ≤ d) (h60 : d < 60) :
    GenuineConflictAt priorityInEmployment victimFrom60 (witness d) :=
  ⟨⟨⟨⟨by simp [witness], rfl, rfl, by simp [witness], rfl, h20, Or.inr rfl⟩, by
      intro e h
      simp only [priorityInEmployment, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩,
      Norm.applies_of_no_exceptions rfl trivial, .exercise, rfl, fun h => Nat.not_le_of_lt h60 (h rfl).2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness has 40 % damage: a civilian victim of war with priority in employment under FZ čl. 10 and 11, and no civilian victim of war under SZ
čl. 103, whose čl. 107 and 120 give the priority. -/
theorem conflict : GenuineConflict priorityInEmployment victimFrom60 :=
  ⟨witness 40, conflict_at 40 (by decide) (by decide)⟩

/-- Control: from 60 % on nothing collides. -/
theorem no_collision_from_60 (s : Applicant) (h : 60 ≤ s.damage) : ¬ Collide priorityInEmployment victimFrom60 s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2.2.2.1, h⟩

/-- The federal right if the canton may set the degree of damage for the rights it regulates (čl. 11 st. 3). -/
def priorityAsCantonSets : Norm Applicant Act :=
  { priorityInEmployment with scope := fun s => priorityInEmployment.scope s ∧ 60 ≤ s.damage }

/-- Control, a reading not taken: then the federal law gives no more than the canton's. -/
theorem no_collision_if_canton_sets_degree (s : Applicant) : ¬ Collide priorityAsCantonSets victimFrom60 s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.1.2.2.2.2.1, ha.1.2⟩

/-- Control, a reading not taken: if the 60 % did not reach the priority in employment, SZ would forbid nothing here. -/
theorem no_collision_if_degree_not_asked (s : Applicant) :
    ¬ Collide priorityInEmployment (victimFrom60For fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1

end BihLaw.Findings.Bih4349
