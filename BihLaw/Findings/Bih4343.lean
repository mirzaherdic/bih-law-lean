import BihLaw.Defeasible

/-!
# BIH-4343: municipality (or canton) that does not secure a right of veterans: the 'pravno lice' is fined 20.000 to 50.000 KM (HNK Zakon o dopunskim pravima branilaca čl. 50) vs neither can be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-3749, on the shape of BIH-2823 and BIH-4127.

**The cantonal law** ("the Law"; Službene novine HNK 6/18, 4/21, 7/22, 11/23, applied in `corpus/`).
* čl. 50: 'Novčanom kaznom od 20.000,00 KM do 50.000,00 KM bit će kažnjeno za prekršaj pravno lice, ako na način propisan ovim Zakonom ne osigura pravo: …
  c) na prioritet pri zapošljavanju (član 17.); … e) na stambeno zbrinjavanje (član 23.); f) nakon smrti korisnika (član 29)'.
* čl. 31 st. 2: the funeral costs of a war invalid 'osiguravaju se u Budžetu jedinica lokalne samouprave'.
* čl. 18 st. 2, 3: the cantonal bodies, the 'jedinice lokalne samouprave', legal persons they founded and public institutions owe priority in hiring; st. 3
  calls them 'Pravna lica iz stava (2)'.
* čl. 25 to 28: housing is secured by the Ministry out of the canton's flats and budget and by the municipalities.
* čl. 51 fines the responsible person apart; not affected.

**The federal law** ("ZP"; 63/14, 19/25): čl. 10 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.'; čl. 2 st. 2
(culpable act); čl. 12 st. 1 (it covers cantonal misdemeanours); čl. 113 st. 2 (it applies where other laws contradict it).

**A municipality and the canton are legal persons**: Zakon o principima lokalne samouprave (49/06, 51/09) čl. 6 'Jedinica lokalne samouprave ima svojstvo
pravnog lica.'; HNK Zakon o Vladi čl. 3 st. 1 'Vlada zastupa Kanton kao pravno lice'.

**The main doubt: the general word 'pravno lice'.** It may leave out those who cannot be liable; then nothing collides (`no_collision_if_only_liable`), and
čl. 50 as a whole keeps addressees (schools, public institutions, companies). Against that reading, more than in BIH-2823: čl. 18 st. 3 itself calls the
municipalities 'pravna lica', and item e, housing, would have no offender left (`housing_empty_if_only_liable`), since the Law puts housing on the canton
and the municipalities alone.

**Priority.** Two legal orders: ZP čl. 113 st. 2 names the law to apply and does not settle the pair
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
-/

namespace BihLaw.Findings.Bih4343

inductive LegalPerson where
  | canton
  | municipality
  /-- a school, public institution, company or another legal person outside ZP čl. 10 -/
  | other
  deriving DecidableEq, Repr

/-- Named in ZP čl. 10. -/
def LegalPerson.IsUnit (p : LegalPerson) : Prop := p = .canton ∨ p = .municipality

/-- The rights used here, of those čl. 50 lists. -/
inductive Right where
  /-- čl. 50 item c, with čl. 17, 18 -/
  | hiringPriority
  /-- item e, with čl. 23 to 28 -/
  | housing
  /-- item f, with čl. 29 to 31: funeral costs of a war invalid or an unemployed demobilised veteran -/
  | funeralCosts
  deriving DecidableEq, Repr

/-- Who has to secure the right under the Law. -/
def Right.OwedBy : Right → LegalPerson → Prop
  | .hiringPriority, _ => True
  | .housing, p => p.IsUnit
  | .funeralCosts, p => p = .municipality

structure Case where
  person : LegalPerson
  right : Right
  /-- it did not secure the right in the way the Law lays down ('na način propisan ovim Zakonom'), the limit of available funds (čl. 4) included -/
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

/-- Čl. 50 (quoted above). Conditions: a legal person that has to secure the right, did not, culpably. Compliant: a fine of 20.000 to 50.000 KM. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
                act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu",
                gazette := "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23", article := "čl. 50" }
    enacted := 20180809
    scope := fun c => c.right.OwedBy c.person ∧ c.notSecured = true ∧ c.culpable = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 20000 ≤ x ∧ x ≤ 50000 }

/-- ZP čl. 10 (quoted above), with the clause of čl. 113 st. 2. Condition: the canton or a municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 10" }
    enacted := 20140814
    scope := fun c => c.person.IsUnit
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => d = .notLiable }

/-- Wherever čl. 50 governs the canton or a municipality, it collides with ZP čl. 10. -/
theorem always_collides (c : Case) (hu : c.person.IsUnit) (h : fineOwed.scope c) : GenuineConflictAt fineOwed notLiable c :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hu,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The witness in words: a municipality culpably puts no money for the funeral costs of war invalids in its budget, as čl. 31 st. 2 requires, and a family
goes without the payment. Čl. 50 item f has the legal person, the municipality, fined; ZP čl. 10 says it cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable :=
  ⟨⟨.municipality, .funeralCosts, true, true⟩, always_collides _ (.inr rfl) ⟨rfl, rfl, rfl⟩⟩

/-- A municipality hires without the priority of čl. 18 st. 2; st. 3 calls it a 'pravno lice'. -/
theorem conflict_hiring : GenuineConflict fineOwed notLiable :=
  ⟨⟨.municipality, .hiringPriority, true, true⟩, always_collides _ (.inr rfl) ⟨trivial, rfl, rfl⟩⟩

/-- The canton does not secure a right to housing it owes. -/
theorem conflict_canton : GenuineConflict fineOwed notLiable :=
  ⟨⟨.canton, .housing, true, true⟩, always_collides _ (.inl rfl) ⟨.inl rfl, rfl, rfl⟩⟩

/-! ## Controls -/

/-- Another legal person can be fined. -/
theorem no_collision_other (c : Case) (h : c.person = .other) : ¬ Collide fineOwed notLiable c :=
  fun ⟨_, h2, _⟩ => h2.1.elim (fun e => LegalPerson.noConfusion (h.symm.trans e)) (fun e => LegalPerson.noConfusion (h.symm.trans e))

/-- The reading not taken: 'pravno lice' means only the legal persons that can be liable for a misdemeanour. -/
def fineOwedOnlyLiable : Norm Case Decision := { fineOwed with scope := fun c => fineOwed.scope c ∧ ¬ c.person.IsUnit }

theorem no_collision_if_only_liable (c : Case) : ¬ Collide fineOwedOnlyLiable notLiable c :=
  fun ⟨h1, h2, _⟩ => h1.1.2 h2.1

/-- On that reading item e of čl. 50 would never have a case. -/
theorem housing_empty_if_only_liable (c : Case) (h : c.right = .housing) : ¬ fineOwedOnlyLiable.applies c := by
  intro ⟨⟨⟨ho, _⟩, hn⟩, _⟩
  rw [h] at ho
  exact hn ho

/-- Čl. 50 as a whole would keep cases: a school that hires without the priority. -/
theorem others_remain_if_only_liable : ∃ c, fineOwedOnlyLiable.applies c :=
  ⟨⟨.other, .hiringPriority, true, true⟩, Norm.applies_of_no_exceptions rfl
    ⟨⟨trivial, rfl, rfl⟩, fun h => h.elim LegalPerson.noConfusion LegalPerson.noConfusion⟩⟩

end BihLaw.Findings.Bih4343
