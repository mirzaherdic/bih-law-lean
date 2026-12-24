import BihLaw.Defects

/-!
# BIH-0844, cross-check (MH-1150)

Second formalization, written without reading `BihLaw.Findings.Bih0844` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1150 and the text in `corpus/` of the Zakon o visokom obrazovanju of
Kanton Sarajevo (36/22, 28/25, "ZVO KS").

**Accreditation exists only at a higher education institution.**

* Čl. 3 tač. e): "'akreditacija' znači nezavisna vanjska ocjena sistema kvaliteta visokoškolske ustanove …"; tač. uuu) and
  čl. 81 st. 1 include the accreditation of study programmes in it.
* Čl. 81 st. 2: "Svaka visokoškolska ustanova obavezna je podnijeti zahtjev za institucionalnu i akreditaciju studijskih
  programa …"; čl. 79 st. 1: "Visokoškolska ustanova podnosi Ministarstvu zahtjev za akreditaciju". No one else applies.
* Čl. 80 st. 4, the 'inicijalna akreditacija' of a new programme: "vrši visokoškolska ustanova kroz proces usvajanja
  elaborata novog studijskog programa". Also only an institution that already exists.

**The new university does not exist when the request is made.** Consent of the Government and the Assembly (čl. 45 st. 3,
čl. 46 st. 1), the minister's decision and the entry in the Registar (čl. 47 st. 1) follow the request, and čl. 53:
"Visokoškolska ustanova može početi raditi i obavljati djelatnost visokog obrazovanja nakon upisa u Registar". Its own
accreditation comes later (čl. 49 st. 3, čl. 78 st. 1).

**Whose programmes count.** Čl. 45 st. 1 asks for the accreditation of "pet studijskih programa za univerzitet u skladu sa
članom 35", and čl. 35 st. 1 defines the university by the programmes it carries out itself. The strict reading is
therefore the programmes of the new university. The model takes a wider one, more favourable to compliance: programmes of
the founder count too (čl. 41 st. 1 speaks of "postojećih studijskih programa na osnivaču" for founders that are higher
education institutions). Programmes of a third institution are not programmes for this university; accreditation is
given to the institution that carries the programme out.
-/

namespace BihLaw.Findings.Bih0844CrossCheck

open BihLaw

/-- Who may found a higher education institution (ZVO KS čl. 40 st. 1, 2, 4). -/
inductive Founder where
  /-- st. 1: the canton, founder of a public institution -/
  | kanton
  /-- st. 2: a domestic higher education institution -/
  | domacaVisokoskolskaUstanova
  /-- st. 2: an institution registered for activity in education, not a higher education institution -/
  | ustanovaUObrazovanju
  /-- st. 2: a foreign legal person registered for activity in education, not a higher education institution, alone -/
  | stranoPravnoLice
  /-- st. 2: a foreign legal person together with a domestic higher education institution -/
  | stranoSaDomacomUstanovom
  /-- st. 4: a foreign accredited university -/
  | straniUniverzitet
  deriving DecidableEq, Repr

/-- University or 'visoka škola' (čl. 33 st. 1). -/
inductive Kind where
  | univerzitet
  | visokaSkola
  deriving DecidableEq, Repr

/-- A request to the Ministry to found a new higher education institution (čl. 41 st. 1). -/
structure Situation where
  founder : Founder
  requested : Kind
  /-- years since the founder (or the domestic institution of a joint founding) was registered -/
  yearsRegistered : Nat
  /-- 'uredna finansijska i poslovna istorija' (čl. 40 st. 2), shown by documents under čl. 41 st. 1 -/
  orderlyHistory : Bool
  /-- čl. 40 st. 3, for a founder that is a higher education institution: one generation of students out of at least five
  programmes in three fields, and internationally recognised research -/
  generationOfStudents : Bool
  /-- the new institution is already entered in the Registar (čl. 47, 53) -/
  newInstitutionEntered : Bool
  /-- the founder's own study programmes that have been accredited -/
  founderAccreditedProgrammes : Nat
  /-- the new institution's study programmes that have been accredited -/
  newAccreditedProgrammes : Nat
  deriving DecidableEq, Repr

/-- The founder is, or includes, a higher education institution. -/
def Founder.isHei : Founder → Bool
  | .domacaVisokoskolskaUstanova | .stranoSaDomacomUstanovom | .straniUniverzitet => true
  | .kanton | .ustanovaUObrazovanju | .stranoPravnoLice => false

/-- Čl. 40 st. 1 to 4: who is admitted as founder of a university. St. 3 binds "Visokoškolska ustanova, prije stjecanja
osnivačkog statusa iz stava (2)", so it asks nothing of an institution that is none. (St. 5 and 6 are about founders of a
'visoka škola'.) -/
def Admitted (s : Situation) : Prop :=
  match s.founder with
  | .kanton => True
  | .domacaVisokoskolskaUstanova => 5 ≤ s.yearsRegistered ∧ s.generationOfStudents = true ∧ s.orderlyHistory = true
  | .ustanovaUObrazovanju => 10 ≤ s.yearsRegistered ∧ s.orderlyHistory = true
  | .stranoPravnoLice => 10 ≤ s.yearsRegistered ∧ s.orderlyHistory = true
  | .stranoSaDomacomUstanovom => 5 ≤ s.yearsRegistered ∧ s.generationOfStudents = true ∧ s.orderlyHistory = true
  | .straniUniverzitet => 20 ≤ s.yearsRegistered

/-- What the law makes possible: accredited programmes exist only where a higher education institution carries them out
(čl. 3 tač. e), 79 st. 1, 80 st. 4, 81 st. 2), and the new one is such an institution only once entered (čl. 47, 53). -/
def Lawful (s : Situation) : Prop :=
  (0 < s.founderAccreditedProgrammes → s.founder.isHei = true) ∧
    (0 < s.newAccreditedProgrammes → s.newInstitutionEntered = true)

/-- What the founder encloses with the request (čl. 45 st. 1). -/
structure Enclosures where
  /-- proof of payment, in KM -/
  payment : Nat
  /-- bank guarantee, in KM -/
  guarantee : Nat
  proofOfProperty : Bool
  /-- proofs of accreditation of programmes of the founder -/
  founderProofs : Nat
  /-- proofs of accreditation of programmes of the new university -/
  newProofs : Nat

def zvoKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Čl. 45 st. 1: "Osnivač uz zahtjev za osnivanje nove visokoškolske ustanove mora priložiti dokaz o uplati 20.000,00 KM …,
zatim dokaz o bankovnoj garanciji (od 500.000,00 do 1.000.000,00 KM), dokaz o imovini, dokaz o akreditaciji pet studijskih
programa za univerzitet u skladu sa članom 35. ovog zakona."

It governs a request by an admitted founder for a university not yet entered. Complying means enclosing all four, and a
proof of accreditation can be enclosed only for a programme that has been accredited. -/
def enclose : Norm Situation Enclosures :=
  { source := zvoKs "čl. 45 st. 1"
    enacted := 20220916
    scope := fun s =>
      s.requested = .univerzitet ∧ s.newInstitutionEntered = false ∧ Admitted s ∧ Lawful s
    deontic := .duty fun s c =>
      c.payment = 20000 ∧ 500000 ≤ c.guarantee ∧ c.guarantee ≤ 1000000 ∧ c.proofOfProperty = true ∧
        5 ≤ c.founderProofs + c.newProofs ∧
        c.founderProofs ≤ s.founderAccreditedProgrammes ∧ c.newProofs ≤ s.newAccreditedProgrammes }

/-- Every admitted founder that is not a higher education institution is asked for what it cannot have. The missing
programmes are derived from `Lawful`, not assumed. -/
theorem impossible_at {s : Situation} (hs : enclose.scope s) (hf : s.founder.isHei = false) :
    ImpossibleDutyAt enclose s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c ⟨_, _, _, _, h5, h1, h2⟩
  obtain ⟨_, hn, _, hl1, hl2⟩ := hs
  have e1 : s.founderAccreditedProgrammes = 0 :=
    Nat.eq_zero_of_not_pos fun h => by simp [hf] at hl1; omega
  have e2 : s.newAccreditedProgrammes = 0 :=
    Nat.eq_zero_of_not_pos fun h => by simp [hn] at hl2; omega
  omega

/-- A domestic institution registered for activity in education for twelve years, with an orderly history, which is no
higher education institution, applies to found a private university. -/
def witness : Situation :=
  { founder := .ustanovaUObrazovanju, requested := .univerzitet, yearsRegistered := 12, orderlyHistory := true
    generationOfStudents := false, newInstitutionEntered := false, founderAccreditedProgrammes := 0
    newAccreditedProgrammes := 0 }

/-- **The defect.** Čl. 40 st. 2 admits the founder of the witness; čl. 45 st. 1 makes it enclose proof that five
programmes are accredited. It has none that could be, being no higher education institution, and the university it wants to
found is not one yet. No set of enclosures complies. -/
theorem defect : ImpossibleDuty enclose :=
  ⟨witness, impossible_at (by simp [enclose, Admitted, Lawful, witness]) rfl⟩

/-- Control: on the wider reading a founder that is a higher education institution with five accredited programmes can
comply, so the duty fails only for founders of the other kinds. -/
theorem hei_founder_can_comply {s : Situation} (h : 5 ≤ s.founderAccreditedProgrammes) :
    ¬ ImpossibleDutyAt enclose s :=
  fun hi => hi.2 ⟨20000, 500000, true, 5, 0⟩
    ⟨rfl, Nat.le_refl _, by decide, rfl, Nat.le_refl _, h, Nat.zero_le _⟩

end BihLaw.Findings.Bih0844CrossCheck
