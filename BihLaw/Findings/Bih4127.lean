import BihLaw.Defeasible

/-!
# BIH-4127: canton, city and municipality fined 3.000 to 10.000 KM for not carrying out their duties to veterans (USK Zakon o dopunskim pravima branilaca čl. 57 st. 1, 2) vs none of them can be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-3660, on the shape of BIH-1512 and BIH-2138.

**The cantonal law** ("the Law"): Zakon o dopunskim pravima branilaca i članova njihovih porodica, Službeni glasnik Unsko-sanskog kantona 31/20 (in force
31. 12. 2020), 9/23, 27/23, 15/25, 13/26 (applied in `corpus/`).
* čl. 57 st. 1: 'Novčanom kaznom u iznosu od 3.000,00 KM do 10.000,00 KM kaznit će se za prekršaj kanton, grad, općina i druge institucije, javna
  preduzeća i druga pravna lica koja ne izvršavaju obaveze iz člana 32. Zakona …, koje svaki od tih organa ima u odnosu na izvršavanje ovog Zakona.'
  The number 32 stands there since 27/23 čl. 24 (16. 12. 2023); before, the text named čl. 28.
* čl. 57 st. 2: the same fine 'za povrede ostalih odredaba ovog Zakona' for 'kanton, grad, općina i druge institucije, javna preduzeća i druga pravna lica'.
* čl. 32: the exemption of veterans from fees and charges for building (st. 1: among them 'Naknade za uređenje gradskog građevinskog zemljišta -
  komunalije', item g, and fees 'u nadležnosti lokalne zajednice, grada / općine', item k); st. 4: 'Sredstva za oslobađanja iz ovog člana obezbijedit
  će se u Budžetu Kantona.' Čl. 33 st. 1 gives the right once, for the veteran's own building within stated sizes.
* čl. 57 st. 4 fines the 'odgovorno lice' apart; it is not affected.

**The federal law** ("ZP"): Zakon o prekršajima (63/14, 19/25).
* čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* čl. 12 st. 1, čl. 15 st. 1: it covers the misdemeanours of cantonal laws.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The offenders are named by the same words** in both laws, so no general word has to be read (unlike BIH-2823), and the cantonal law itself calls the act a
'prekršaj'. To read čl. 57 as limited to those who can be liable would leave its words 'kanton, grad, općina' without any case
(`named_units_never_reached_if_read_down`).

**Kind.** Two duties on the decision about the misdemeanour.

**Priority.** Two legal orders: ZP čl. 113 st. 2 names the norm to apply and does not settle the pair
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
-/

namespace BihLaw.Findings.Bih4127

/-- The offenders of čl. 57 st. 1 and 2. -/
inductive Offender where
  | canton
  | city
  | municipality
  /-- 'druge institucije, javna preduzeća i druga pravna lica' -/
  | other
  deriving Repr, DecidableEq

/-- Named in ZP čl. 10. -/
def Offender.IsUnit (o : Offender) : Prop := o = .canton ∨ o = .city ∨ o = .municipality

structure Case where
  offender : Offender
  /-- the obligation the offender itself has under the Law comes from this article ('koje svaki od tih organa ima') -/
  article : Nat
  /-- it was not carried out, culpably (ZP čl. 2 st. 2) -/
  notCarriedOut : Bool
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

/-- The fine of čl. 57 under the conditions `which` on the article broken. Compliant: a fine of 3.000 to 10.000 KM. -/
def fineOwed (paragraph : String) (which : Nat → Prop) : Norm Case Decision :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
                gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article := paragraph }
    scope := fun c => which c.article ∧ c.notCarriedOut = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 3000 ≤ x ∧ x ≤ 10000 }

/-- Čl. 57 st. 1 (quoted above). Conditions: an offender of the list, its own obligation under čl. 32, not carried out. -/
def st1 : Norm Case Decision := fineOwed "čl. 57 st. 1" (· = 32)

/-- Čl. 57 st. 2 (quoted above). Conditions: an offender of the list, its own obligation under another provision of the Law, not carried out. -/
def st2 : Norm Case Decision := fineOwed "čl. 57 st. 2" (· ≠ 32)

/-- ZP čl. 10 (quoted above). Condition: the offender is the canton, a city or a municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 10" }
    enacted := 20140814
    scope := fun c => c.offender.IsUnit
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => d = .notLiable }

/-- Wherever čl. 57 governs a canton, city or municipality, it collides with ZP čl. 10. -/
theorem always_collides (p : String) (which : Nat → Prop) (c : Case) (hu : c.offender.IsUnit) (hw : which c.article)
    (hn : c.notCarriedOut = true) : GenuineConflictAt (fineOwed p which) notLiable c :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hw, hn⟩, Norm.applies_of_no_exceptions rfl hu,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The witness in words: a municipality charges a veteran who meets the conditions of čl. 33 st. 1 for the arrangement of building land, from which
čl. 32 st. 1 item g exempts them. Čl. 57 st. 1 has the municipality fined 3.000 to 10.000 KM; ZP čl. 10 says it cannot be liable. -/
theorem conflict : GenuineConflict st1 notLiable :=
  ⟨⟨.municipality, 32, true⟩, always_collides _ _ _ (.inr (.inr rfl)) rfl rfl⟩

/-- The canton does not provide the funds of čl. 32 st. 4 in its budget. -/
theorem conflict_canton : GenuineConflict st1 notLiable :=
  ⟨⟨.canton, 32, true⟩, always_collides _ _ _ (.inl rfl) rfl rfl⟩

/-- St. 2: a city does not give a veteran the priority in employment of čl. 22 st. 8. -/
theorem conflict_st2 : GenuineConflict st2 notLiable :=
  ⟨⟨.city, 22, true⟩, always_collides _ _ _ (.inr (.inl rfl)) (by decide) rfl⟩

/-- Control: another legal person, such as a public company, can be fined. -/
theorem no_collision_other (p : String) (which : Nat → Prop) (a : Nat) (b : Bool) : ¬ Collide (fineOwed p which) notLiable ⟨.other, a, b⟩ :=
  fun ⟨_, h, _⟩ => by rcases h.1 with h | h | h <;> exact Offender.noConfusion h

/-- The reading not taken: čl. 57 reaches only those who can be liable under ZP čl. 10. -/
def readDown (n : Norm Case Decision) : Norm Case Decision := { n with scope := fun c => n.scope c ∧ ¬ c.offender.IsUnit }

theorem no_collision_if_read_down (n : Norm Case Decision) (c : Case) : ¬ Collide (readDown n) notLiable c :=
  fun ⟨h1, h2, _⟩ => h1.1.2 h2.1

/-- On that reading the words 'kanton, grad, općina' of čl. 57 would never have a case. -/
theorem named_units_never_reached_if_read_down (n : Norm Case Decision) (c : Case) (hu : c.offender.IsUnit) : ¬ (readDown n).applies c :=
  fun h => h.1.2 hu

end BihLaw.Findings.Bih4127
