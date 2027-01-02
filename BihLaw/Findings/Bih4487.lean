import BihLaw.Defeasible

/-!
# BIH-4487: municipality that does not secure a right of veterans: the 'pravna osoba' is fined 500 to 5.000 KM (ŽZH Zakon o dopunskim pravima branitelja čl. 53) vs it cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-3795, as its counterpart BIH-4343 (Hercegovačko-neretvanski kanton, MH-3749); the shape of BIH-2823.

**The cantonal law** ("the Law"; Narodne novine ŽZH 3/20, 17/20, 9/22, 22/22, applied in `corpus/`).
* čl. 53: 'Novčanom kaznom u iznosu od 500,00 do 5000,00 KM kaznit će se za prekršaj pravna osoba ako na način propisan ovim Zakonom ne osigura prava: … c) na stambeno zbrinjavanje (članak 21.);
  d) nakon smrti korisnika (članak 27.); e) na ostala prava branitelja i članova njihovih obitelji (članak 30.)'; čl. 30 b) is the priority in employment.
* čl. 32 st. 2: the cantonal bodies, 'jedinice lokalne samouprave kao i sve pravne osobe čiji je utemeljitelj Županija, jedinica lokalne samouprave' and others 'dužni su prilikom prijema u radni odnos osigurati
  prioritet'; st. 5 calls them 'Pravne osobe iz stavka (2)'.
* čl. 21 to 26: housing is the aid of the canton's ministry and the subsidies for fees of the municipalities; čl. 27 to 29: the rights after death are paid by the canton's ministry.
* čl. 54 fines the responsible person apart; not affected.

**The federal law** ("ZP"; 63/14, 19/25): čl. 10 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.'; čl. 2 st. 2
(culpable act); čl. 12 st. 1 (it covers cantonal misdemeanours); čl. 113 st. 2 (it applies where other laws contradict it).

**A municipality is a legal person**: Zakon o principima lokalne samouprave (49/06, 51/09) čl. 6 and ŽZH Zakon o lokalnoj samoupravi (3/09, 18/11, 11/17) čl. 4, 'Jedinica lokalne samouprave ima svojstvo pravne osobe.'
No text read says so of the canton, so the theorems with a witness are on the municipality.

**The subsidies** (čl. 25, 'mogu se … subvencionirati') are left to the municipality's rules, so not giving one is a breach only against those rules. The theorem rests on hiring, where čl. 32 st. 2 is an order.

**The main doubt: the general word 'pravna osoba'.** It may leave out those who cannot be liable; then nothing collides (`no_collision_if_only_liable`), and
čl. 53 as a whole keeps addressees (schools, institutions, companies). Against that reading, as in BIH-4343: čl. 32 st. 5 itself calls the municipalities 'pravne osobe', and items c and d, housing and the rights
after death, would have no offender left (`housing_and_death_empty_if_only_liable`), since the Law puts them on the canton and the municipalities alone. No words decide.

**Priority.** Two legal orders: ZP čl. 113 st. 2 names the law to apply and does not settle the pair
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
-/

namespace BihLaw.Findings.Bih4487

inductive LegalPerson where
  | canton
  | municipality
  /-- a school, public institution or company of the kinds čl. 32 st. 2 lists: bound by the Law, outside ZP čl. 10 -/
  | other
  deriving DecidableEq, Repr

/-- Named in ZP čl. 10. -/
def LegalPerson.IsUnit (p : LegalPerson) : Prop := p = .canton ∨ p = .municipality

/-- The rights used here, of those čl. 53 lists. -/
inductive Right where
  /-- čl. 53 item e, with čl. 30 b, 32 -/
  | hiringPriority
  /-- item c, with čl. 21 to 26 -/
  | housing
  /-- item d, with čl. 27 to 29 -/
  | afterDeath
  deriving DecidableEq, Repr

/-- Who has to secure the right under the Law. -/
def Right.OwedBy : Right → LegalPerson → Prop
  | .hiringPriority, _ => True
  | .housing, p => p.IsUnit
  | .afterDeath, p => p = .canton

structure Case where
  person : LegalPerson
  right : Right
  /-- it did not secure the right in the way the Law lays down ('na način propisan ovim Zakonom') -/
  notSecured : Bool
  /-- ZP čl. 2 st. 2 -/
  culpable : Bool
  deriving Repr

/-- The decision on the misdemeanour of the legal person. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

/-- Čl. 53 (quoted above). Conditions: a legal person that has to secure the right, did not, culpably. Compliant: a fine of 500 to 5.000 KM. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
                act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji",
                gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22", article := "čl. 53" }
    enacted := 20200222
    scope := fun c => c.right.OwedBy c.person ∧ c.notSecured = true ∧ c.culpable = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 500 ≤ x ∧ x ≤ 5000 }

/-- ZP čl. 10 (quoted above), with the clause of čl. 113 st. 2. Condition: the canton or a municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 10" }
    enacted := 20140814
    scope := fun c => c.person.IsUnit
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => d = .notLiable }

/-- Wherever čl. 53 governs the canton or a municipality, it collides with ZP čl. 10. -/
theorem always_collides (c : Case) (hu : c.person.IsUnit) (h : fineOwed.scope c) : GenuineConflictAt fineOwed notLiable c :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hu,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The witness in words: a municipality culpably hires another candidate although an unemployed veteran with equal qualifications, who never used the priority before, applied; čl. 32 st. 2 orders it to secure the
priority and st. 5 calls it a 'pravna osoba'. Čl. 53 item e has it fined; ZP čl. 10 says it cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable :=
  ⟨⟨.municipality, .hiringPriority, true, true⟩, always_collides _ (.inr rfl) ⟨trivial, rfl, rfl⟩⟩

/-- A municipality withholds, against its own rules made under čl. 25 and 26, a subsidy for the fees of building land. -/
theorem conflict_fee_subsidy : GenuineConflict fineOwed notLiable :=
  ⟨⟨.municipality, .housing, true, true⟩, always_collides _ (.inr rfl) ⟨.inr rfl, rfl, rfl⟩⟩

/-! ## Controls -/

/-- Another legal person can be fined. -/
theorem no_collision_other (c : Case) (h : c.person = .other) : ¬ Collide fineOwed notLiable c :=
  fun ⟨_, h2, _⟩ => h2.1.elim (fun e => LegalPerson.noConfusion (h.symm.trans e)) (fun e => LegalPerson.noConfusion (h.symm.trans e))

/-- The reading not taken: 'pravna osoba' means only the legal persons that can be liable for a misdemeanour. -/
def fineOwedOnlyLiable : Norm Case Decision := { fineOwed with scope := fun c => fineOwed.scope c ∧ ¬ c.person.IsUnit }

theorem no_collision_if_only_liable (c : Case) : ¬ Collide fineOwedOnlyLiable notLiable c :=
  fun ⟨h1, h2, _⟩ => h1.1.2 h2.1

/-- On that reading items c and d of čl. 53 would never have a case. -/
theorem housing_and_death_empty_if_only_liable (c : Case) (h : c.right = .housing ∨ c.right = .afterDeath) : ¬ fineOwedOnlyLiable.applies c := by
  intro ⟨⟨⟨ho, _⟩, hn⟩, _⟩
  rcases h with h | h <;> rw [h] at ho
  · exact hn ho
  · exact hn (.inl ho)

/-- Čl. 53 as a whole would keep cases: a school that hires without the priority. -/
theorem others_remain_if_only_liable : ∃ c, fineOwedOnlyLiable.applies c :=
  ⟨⟨.other, .hiringPriority, true, true⟩, Norm.applies_of_no_exceptions rfl
    ⟨⟨trivial, rfl, rfl⟩, fun h => h.elim LegalPerson.noConfusion LegalPerson.noConfusion⟩⟩

end BihLaw.Findings.Bih4487
