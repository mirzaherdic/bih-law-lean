import BihLaw.Defeasible

/-!
# BIH-4047: a patient's health data asked for by the chamber, Županija Zapadnohercegovačka

* Cantonal Zakon o zdravstvenoj zaštiti (KZ; Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22) čl. 116 st. 1: 'Zdravstveni djelatnici dužni su
  čuvati kao profesionalnu tajnu sve što znaju o zdravstvenom stanju pacijenta.' St. 5: 'Iznimno od odredbe stavka (3) ovoga članka, osobe iz stavka (1) i (2) ovoga
  članka obvezne su podatke o zdravstvenome stanju pacijenta saopćiti na zahtjev nadležnog ministarstva zdravstva, drugih tijela državne uprave sukladno posebnim
  propisima, mjerodavne komore ili u kaznenom odnosno parničnom postupku, kada su pozvani u svojstvu svjedoka, sukladno propisima o kaznenom odnosno parničnom postupku.'
* FBiH Zakon o evidencijama u oblasti zdravstva (FE; Službene novine Federacije BiH 37/12, in force 11. 5. 2012) čl. 63 st. 5: 'Dužnosti čuvanja tajnosti podataka nadležni
  zdravstveni radnici i zdravstveni saradnici mogu biti oslobođeni samo na osnovu pisanog ili drugog jasno i nedvosmisleno izrečenog pristanka pacijenta ili na zahtjev
  tužilaštva, odnosno suda u sudskom postupku u skladu sa Zakonom o krivičnom postupku …, Zakonom o parničnom postupku … i Zakonom o pravima, obavezama i odgovornostima
  pacijenata …'

**'Sukladno posebnim propisima' (KZ st. 5) is read with the other administrative bodies only.** It stands right after them and before the comma and the chamber, and the last
item of the list has a 'sukladno' clause of its own, which it would not need if one clause covered the list. An inference. If the clause covered the chamber too, a bare request would create
no duty (`no_collision_if_special_rule_for_all`).

**Is a chamber a 'drugi organ kada je to propisano zakonom'?** The patients' rights law (FP; 40/10) čl. 35 st. 1 lets data from the documentation be delivered without consent 'na
zahtjev suda, drugog organa kada je to propisano zakonom', and FE čl. 63 st. 5 ends with 'u skladu sa' that law. The reading adopted is no: KZ čl. 190 founds the chambers as
'strukovne udruge' with the status of a legal person, and the Zakon o upravnom postupku čl. 1 keeps 'organi' (st. 1) apart from 'druga pravna lica' with public powers (st. 3). Against it: the
chamber issues and takes away licences (KZ čl. 191) and its statute settles its 'javne ovlasti' (čl. 192), so by function it may be such a body; and a cantonal law is a 'zakon'. No clause decides.
If it is one, nothing collides (`no_collision_if_chamber_is_body`).

**The federal health care law** (46/10) čl. 138 st. 5 has the words of KZ st. 5. Whether the later FE displaced it is BIH-4171. If it still stands beside FE čl. 63 st. 5 as the special rule,
federal law itself has the worker speak, and nothing collides with the canton (`no_collision_if_federal_twin_stands`).

**The patients' rights law čl. 28 st. 4** ('mogu biti oslobođeni samo …') is not the second norm. It is in force since 22. 7. 2010; 46/10 was published on 2. 8. 2010 and is in force since 10. 8. 2010. The
later čl. 138 st. 5 prevails over it within federal law (`patients_law_gives_way`), so it forbids nothing here.

**Doctors.** The later Zakon o liječništvu (56/13) čl. 44 st. 2 has a doctor show the documentation to the chamber 'u skladu sa posebnim propisima'. It is written as an exception in its widest
reading, and the witness is a nurse.

**Priority.** Two legal orders and no clause that one gives way to the other. Health care is a shared competence (Ustav FBiH čl. III.2 b).
-/

namespace BihLaw.Findings.Bih4047

open BihLaw

def records (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o evidencijama u oblasti zdravstva", gazette := "Službene novine Federacije BiH 37/12", article := article }

def patients (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima, obavezama i odgovornostima pacijenata", gazette := "Službene novine Federacije BiH 40/10"
    article := article }

def healthCare (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti", gazette := "Službene novine Federacije BiH 46/10, 75/13", article := article }

def doctors (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o liječništvu", gazette := "Službene novine Federacije BiH 56/13", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article := article }

inductive Worker where
  | doctor
  /-- Any other 'zdravstveni djelatnik', such as a nurse. -/
  | otherHealthWorker
  /-- 'Zdravstveni suradnik'. -/
  | associate
  /-- Other staff, students and pupils in practical training (KZ čl. 116 st. 2). -/
  | otherStaff
  deriving DecidableEq, Repr

inductive Requester where
  | competentMinistry
  | otherAdministration
  | competentChamber
  | prosecutor
  | court
  | someoneElse
  deriving DecidableEq, Repr

/-- A request for the data on a patient's health that a worker holds. -/
structure Request where
  worker : Worker
  /-- The worker works in the canton whose law is applied. -/
  inCanton : Bool
  /-- The data stand in the patient's medical documentation (FE čl. 63; FP čl. 27). -/
  inDocumentation : Bool
  requester : Requester
  /-- A special regulation gives the requester these data. -/
  specialRule : Bool
  /-- The patient has consented, in writing or otherwise clearly and unambiguously. -/
  consent : Bool
  /-- The request is made in criminal or civil proceedings under the rules on them. -/
  inProceedings : Bool
  /-- The worker is summoned as a witness in them. -/
  summonedAsWitness : Bool
  /-- The protection of other people's life, safety or health requires the data, or the data protection rules admit them without consent (FP čl. 35 st. 1). -/
  otherGroundOfArt35 : Bool

inductive Act where
  | handOver
  | keepSecret
  deriving DecidableEq, Repr

/-- The list shared by KZ čl. 116 st. 5, FBiH 46/10 čl. 138 st. 5 and the law of Posavina čl. 72a st. 4. `chamberNeeds` is what the chamber's request needs beyond
the chamber being the competent one. -/
def Listed (chamberNeeds : Request → Prop) (s : Request) : Prop :=
  s.requester = .competentMinistry ∨ (s.requester = .otherAdministration ∧ s.specialRule = true) ∨
    (s.requester = .competentChamber ∧ chamberNeeds s) ∨ (s.inProceedings = true ∧ s.summonedAsWitness = true)

/-- A cantonal duty to hand the data over (KZ čl. 116 st. 5, quoted above). Conditions encoded: work in the canton and a requester of the list. The persons of st. 1 and 2 are
every `Worker`. -/
def disclosureWith (src : Source) (chamberNeeds : Request → Prop) : Norm Request Act :=
  { source := src
    scope := fun s => s.inCanton = true ∧ Listed chamberNeeds s
    deontic := .duty fun _ a => a = .handOver }

/-- The reading adopted: 'sukladno posebnim propisima' belongs to the other administrative bodies only. -/
def disclosure : Norm Request Act := disclosureWith (cantonal "čl. 116 st. 5") fun _ => True

/-- FE čl. 63 st. 5 (quoted above). Conditions encoded: a health worker or associate, and data in the medical documentation. Exceptions: consent; a prosecutor or court in
proceedings; the grounds of FP čl. 35 st. 1 other than a request by a body; for doctors, 56/13 čl. 44 st. 2. `more` holds what a further reading adds. -/
def secrecyWith (more : List (Exception Request)) : Norm Request Act :=
  { source := records "čl. 63 st. 5"
    enacted := 20120511
    scope := fun s => s.worker ≠ .otherStaff ∧ s.inDocumentation = true
    exceptions :=
      [ { source := records "čl. 63 st. 5", holds := fun s => s.consent = true },
        { source := records "čl. 63 st. 5", holds := fun s => (s.requester = .prosecutor ∨ s.requester = .court) ∧ s.inProceedings = true },
        { source := patients "čl. 35 st. 1", holds := fun s => s.otherGroundOfArt35 = true },
        { source := doctors "čl. 44 st. 2"
          holds := fun s => s.worker = .doctor ∧ s.requester ≠ .someoneElse } ] ++ more
    deontic := .duty fun _ a => a = .keepSecret }

/-- The reading adopted: no further exception. -/
def secrecy : Norm Request Act := secrecyWith []

/-- Witness: a nurse in a hospital of the canton treated a patient and wrote the nursing card. The chamber of nurses, looking into a breach of the code of ethics, asks her for the
patient's data from it. No special regulation gives the chamber these data, the patient has not consented, there are no court proceedings and nobody is in danger. -/
def witness : Request :=
  { worker := .otherHealthWorker, inCanton := true, inDocumentation := true, requester := .competentChamber, specialRule := false, consent := false
    inProceedings := false, summonedAsWitness := false, otherGroundOfArt35 := false }

theorem secrecy_applies : secrecy.applies witness := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro e h
  simp only [secrecy, secrecyWith, List.append_nil, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h | h <;> subst h <;> simp [witness]

/-- The cantonal law has the nurse hand the data over because the competent chamber asks; the federal law keeps the nurse bound to secrecy because nobody named there has released
the nurse. -/
theorem conflict : GenuineConflict disclosure secrecy :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inl ⟨rfl, trivial⟩))⟩, secrecy_applies,
    fun _ ⟨h, h'⟩ => Act.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if 'sukladno posebnim propisima' covered the chamber too, its request without a special rule would collide with nothing. -/
theorem no_collision_if_special_rule_for_all (src : Source) (s : Request) (hc : s.requester = .competentChamber) (hr : s.specialRule = false)
    (hw : s.summonedAsWitness = false) : ¬ Collide (disclosureWith src fun s => s.specialRule = true) secrecy s := by
  intro ⟨ha, _, _⟩
  rcases ha.1.2 with h | h | h | h <;> simp_all

/-- FP čl. 35 st. 1 with a chamber counted as a 'drugi organ' whose request a law provides for. -/
def chamberAsBody : Exception Request :=
  { source := patients "čl. 35 st. 1", holds := fun s => s.requester = .competentChamber }

/-- Control: if the chamber is such a body, a request by it collides with nothing. -/
theorem no_collision_if_chamber_is_body (a : Norm Request Act) (s : Request) (hc : s.requester = .competentChamber) :
    ¬ Collide a (secrecyWith [chamberAsBody]) s :=
  not_collide_of_defeated_right ⟨chamberAsBody, by simp [secrecyWith], hc⟩

/-- FBiH 46/10 čl. 138 st. 5 as a special rule that still stands beside FE čl. 63 st. 5. -/
def federalTwin : Exception Request :=
  { source := healthCare "čl. 138 st. 5", holds := Listed fun _ => True }

/-- Control: if the federal twin stands, the cantonal duty collides with nothing at all. -/
theorem no_collision_if_federal_twin_stands (src : Source) (s : Request) :
    ¬ Collide (disclosureWith src fun _ => True) (secrecyWith [federalTwin]) s :=
  fun h => not_collide_of_defeated_right ⟨federalTwin, by simp [secrecyWith], h.1.1.2⟩ h

/-- Control: with the patient's consent nothing collides. -/
theorem no_collision_with_consent (a : Norm Request Act) (s : Request) (h : s.consent = true) : ¬ Collide a secrecy s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-! ## The patients' rights law within federal law -/

/-- FP čl. 28 st. 4: 'Dužnosti čuvanja tajnosti podataka, fizička lica iz st. 1. i 2. ovog člana, mogu biti oslobođeni samo na osnovu pisanog ili drugog jasno i nedvosmisleno
izrečenog pristanka pacijenta ili u slučajevima predviđenim propisima o krivičnom postupku … kao i propisima o parničnom postupku.' -/
def patientsSecrecy : Norm Request Act :=
  { source := patients "čl. 28 st. 4"
    enacted := 20100722
    scope := fun s => s.inDocumentation = true
    exceptions :=
      [ { source := patients "čl. 28 st. 4", holds := fun s => s.consent = true },
        { source := patients "čl. 28 st. 4", holds := fun s => s.inProceedings = true },
        { source := patients "čl. 35 st. 1", holds := fun s => s.otherGroundOfArt35 = true } ]
    deontic := .duty fun _ a => a = .keepSecret }

/-- FBiH 46/10 čl. 138 st. 5: 'lica iz st. 1. i 2. ovog člana obavezna su podatke o zdravstvenom stanju pacijenta saopštiti na zahtjev nadležnog ministarstva zdravstva, drugih
organa državne uprave u skladu sa posebnim propisima, nadležne komore …'. -/
def federalDisclosure : Norm Request Act :=
  { source := healthCare "čl. 138 st. 5"
    enacted := 20100810
    scope := Listed fun _ => True
    deontic := .duty fun _ a => a = .handOver }

/-- The later federal rule prevails: čl. 28 st. 4 is not strictly narrower, since it also covers requests by persons outside the list. -/
theorem patients_law_gives_way : Settled federalDisclosure patientsSecrecy := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have h' := h.2.2.1 { witness with requester := .someoneElse } rfl
    rcases h' with h' | h' | h' | h' <;> simp [witness] at h'
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact h.elim id fun h => h.1

end BihLaw.Findings.Bih4047
