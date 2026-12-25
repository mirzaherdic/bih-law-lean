import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2073: the building permit of a person allotted town building land who pays the development fee in instalments: issued on the instalment contract (Županija Posavska, Zakon o prostornom uređenju i građenju Županije Posavske čl. 62 st. 4, čl. 127 st. 7) vs not before proof that the fee was paid (FBiH Zakon o građevinskom zemljištu čl. 62 st. 4)

Canton: Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24). Federation: Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (ZGZ; Službene
novine Federacije BiH 67/05, with the judgment U-64/17, 94/18, applied in `corpus/`). Formalized in MH-1493, one reading for BIH-2073 to BIH-2078.

* Cantonal čl. 62 st. 4: "Izuzetno, nadležna gradska/općinska služba i investitor mogu ugovorom regulirati plaćanje iznosa u obrocima, pri čemu cjelokupni
iznos mora biti uplaćen prije izdavanje odobrenja za uporabu i početka korištenja objekta, ali ne duže od tri godine od dana
izdavanja odobrenja za građenje."
* Cantonal čl. 127 st. 7: "Investitor je dužan da u roku od 10 dana po prijemu rješenja dostavi dokaze da su plaćeni troškovi uređenja
građevinskog zemljišta, naknada za pogodnost i naknada za korištenje građevinskog zemljišta ili kopiju ugovora sa
gradom/općinom o plaćanju iznosa na rate do završetka gradnje građevine, ukoliko postoji takva mogućnost."
* Cantonal čl. 127 st. 2: "Odobrenje za građenje je upravni akt koji izdaje nadležna gradska/općinska služba …, ako se utvrdi da su ispunjeni
uvjeti propisani ovim zakonom"
* Federal čl. 62 st. 4: "Licu kome je dodijeljeno gradsko građevinsko zemljište ne može se izdati odobrenje za građenje, niti se može izvršiti
uknjižba prava korišćenja zemljišta radi građenja u katastru nekretnina, odnosno u zemljišnoj knjizi, dok ne podnese dokaz da je
platilo naknadu za zemljište i naknadu za uređenje zemljišta."

**What counts as proof** (`ProofReading`).
* `.payment`, on which the theorem rests: 'dokaz da je platilo' is proof of a payment made. The verb is in the past tense, both fees are named whole,
  and čl. 63 st. 6 lets nobody off a fee outside the cases of the law. The cantonal law itself sets proof of payment and contract side by side as two
  different things, the second an exception ('Izuzetno') to paying first.
* `.contract`: a contract to pay later is also proof. Then nothing collides (`no_collision_if_contract_is_proof`).

**'ukoliko postoji takva mogućnost'** is read as pointing to the clause of the same canton's law that lets the parties contract for instalments: the
possibility exists where that contract was made. It is not read as a clause giving way to federal law, which it does not name.

**Time** (`TimeReading`). The Zakon o stvarnim pravima (ZSP; 66/13, 100/13, 32/19) entered into force on 5 September 2013 and began to apply six months later
(čl. 374), on 5 March 2014; from then on rules that govern the disposal of state-owned immovables differently do not apply (čl. 370 st. 1). The cantonal law is later.
* `.continues`, on which the theorem rests: čl. 62 st. 4 still binds for persons allotted land before that day. ZSP does not list the building land law among
  the laws it repeals (čl. 371 st. 1) but has it aligned (st. 2); čl. 62 st. 4 governs a permit and a fee, not a disposal, and ZSP has no
  rule on either it could collide with (čl. 371 st. 3); čl. 61 st. 1 and čl. 62 st. 1 of the cantonal law of 2016 name the building land law 67/05 as the law on these fees, and čl. 126 st. 1 still takes
the decision by which the investor acquired the 'pravo korištenja' as proof of the right to build.
* `.ended`: the whole regime of allotted land ended that day. Then nothing collides (`no_collision_if_ended`).
Of the persons allotted land: a right of use held on the day ZSP entered into force became ownership (čl. 339, 347 st. 4),
so the year of čl. 49 st. 1 no longer threatens it, and its holder is still a person to whom the land 'je dodijeljeno'. Allotment procedures begun before ZSP
applied end under the old rules (čl. 372), which gives later cases of the same kind.

**Permission.** The cantonal provision is encoded as allowing the permit, the weaker reading: once the conditions are met the body in fact has to
issue it. The federal provision forbids issuing it.

**Priority.** Two legal orders (`unsettled_of_order_ne`). That the federal rule is the higher one names the norm to apply and settles nothing. The cantonal
reference to the building land law for the fee is no clause giving way to it: the same article then makes its own exception on instalments.

Modelling choices. The contract covers the development fee only; that the fee for the land itself is paid stands in the cantonal scope, so the case is
the narrowest one. Investors who were not allotted town building land (own land, land bought later) are outside the federal rule
(`no_collision_without_allotment`). The registration of the right in the land register, also barred by čl. 62 st. 4, is left out.
-/

namespace BihLaw.Findings.Bih2073

/-- An investor's request for a building permit. Days are written `YYYYMMDD`, sums in KM. -/
structure Request where
  /-- A final ruling allotted the investor town building land for use for building (ZGZ čl. 48, 62 st. 1). -/
  allotted : Bool
  allottedOn : Nat
  /-- The right was lost by a ruling (ZGZ čl. 49, 50). -/
  rightLost : Bool
  requestedOn : Nat
  /-- Every condition for the permit other than the development fee is met. -/
  otherConditions : Bool
  /-- The fee for the allotted land and what the investor has proved to have paid of it. -/
  landFee : Nat
  landPaid : Nat
  /-- The fee for the development of the land and what the investor has proved to have paid of it. -/
  developmentFee : Nat
  developmentPaid : Nat
  /-- A contract on paying the development fee in instalments has been concluded with the competent service and submitted. -/
  contract : Bool
  /-- Months from the building permit to the last instalment ("ne duže od tri godine od dana izdavanja odobrenja za građenje"). -/
  monthsToLast : Nat
  /-- The contract has the whole sum paid before the use permit and the start of use. -/
  lastBeforeUse : Bool
  /-- The land was allotted undeveloped and the user develops it himself (ZGZ čl. 72 st. 2). -/
  developsHimself : Bool
  /-- The parcel was allotted under ZGZ čl. 90 free of the fee (čl. 91). -/
  freeOfFee : Bool
  deriving Repr

inductive Decision where
  | issuePermit
  | withholdPermit
  deriving DecidableEq, Repr

/-- What 'dokaz da je platilo' means. -/
inductive ProofReading where
  | payment
  | contract
  deriving DecidableEq, Repr

/-- Whether čl. 62 st. 4 still binds once the ZSP applies. -/
inductive TimeReading where
  | continues
  | ended
  deriving DecidableEq, Repr

/-- The day the ZSP began to apply: six months after 5 September 2013 (čl. 374). -/
def zspApplies : Nat := 20140305

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

def zgzSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- The cantonal provisions quoted above: with the instalment contract in place of proof of payment the permit may be issued.

Conditions encoded: the other conditions for the permit are met, the fee for the land is paid, a contract on instalments of the development fee stands
with the terms the law asks for, and the law is in force. 6/16 was published on 18 July 2016 and entered into force on the eighth day after (čl. 205). -/
def cantonal : Norm Request Decision :=
  { source := cantonSrc "čl. 62 st. 4, čl. 127 st. 7"
    enacted := 20160726
    scope := fun s => s.otherConditions = true ∧ s.landFee ≤ s.landPaid ∧ s.contract = true ∧ s.monthsToLast ≤ 36 ∧ s.lastBeforeUse = true ∧
      20160726 ≤ s.requestedOn
    deontic := .permission fun _ d => d = .issuePermit }

/-- ZGZ čl. 72 st. 2: "Ako je dodijeljeno gradsko građevinsko zemljište koje nije uređeno, korisnik tog zemljišta dužan je da izvrši uređenje …, u
kojem slučaju korisnik zemljišta nije dužan da plati naknadu za uređenje zemljišta." -/
def ownDevelopment : Exception Request :=
  { source := zgzSrc "čl. 72 st. 2", holds := fun s => s.developsHimself = true }

/-- ZGZ čl. 91: "Dodjela građevinskog zemljišta u skladu sa članom 90. bit će oslobođena … obaveze plaćanja naknade ukoliko je podnosilac
zahtjeva platio takvu naknadu prije otkazivanja …" -/
def freeAllotment : Exception Request :=
  { source := zgzSrc "čl. 91", holds := fun s => s.freeOfFee = true }

/-- ZSP čl. 370 st. 1: "Početkom primjene ovog zakona prestaje primjena svih važećih propisa koji pitanja raspolaganja nekretninama u državnom
vlasništvu određuju na drugačiji način u odnosu na odredbe ovog zakona." It reaches čl. 62 st. 4 only on the reading `.ended`. -/
def zspException (t : TimeReading) : Exception Request :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o stvarnim pravima",
                gazette := "Službene novine Federacije BiH 66/13, 100/13, 32/19 (presuda Ustavnog suda FBiH)", article := "čl. 370 st. 1" }
    holds := fun s => t = .ended ∧ zspApplies ≤ s.requestedOn }

/-- The proof the federal rule asks for has been submitted. -/
def Proved : ProofReading → Request → Prop
  | .payment, s => s.landFee ≤ s.landPaid ∧ s.developmentFee ≤ s.developmentPaid
  | .contract, s => s.landFee ≤ s.landPaid ∧ (s.developmentFee ≤ s.developmentPaid ∨ s.contract = true)

/-- Federal čl. 62 st. 4, quoted above: no permit before proof that both fees were paid.

Conditions encoded: a person allotted town building land ("Licu kome je dodijeljeno gradsko građevinsko zemljište"), before the ZSP began to apply
(later sales and rights of building are left out, since it is open whether they are a 'dodjela'), whose right was not lost; the law is in force since 16 May
2003 (čl. 97). -/
def federal (r : ProofReading) (t : TimeReading) : Norm Request Decision :=
  { source := zgzSrc "čl. 62 st. 4"
    enacted := 20030516
    scope := fun s => s.allotted = true ∧ s.allottedOn < zspApplies ∧ s.rightLost = false ∧ 20030516 ≤ s.requestedOn
    exceptions := [ownDevelopment, freeAllotment, zspException t]
    deontic := .duty fun s d => d = .issuePermit → Proved r s }

/-- Witness: town building land in Orašje allotted by a ruling final on 11 March 2013; request of 3 October 2016. The fee for the land (6 000 KM) is paid, of the
development fee (12 000 KM) one instalment of 2 000 KM; the contract has the rest paid at most 36 months after the permit. -/
def witness : Request :=
  { allotted := true, allottedOn := 20130311, rightLost := false, requestedOn := 20161003, otherConditions := true,
    landFee := 6000, landPaid := 6000, developmentFee := 12000, developmentPaid := 2000, contract := true,
    monthsToLast := 24, lastBeforeUse := true, developsHimself := false, freeOfFee := false }

theorem unsettled (r : ProofReading) (t : TimeReading) :
    ¬ Settled cantonal (federal r t) ∧ ¬ Settled (federal r t) cantonal :=
  unsettled_of_order_ne (by simp [cantonal, federal, cantonSrc, zgzSrc]) (fun h => h) (fun h => h)

theorem collide : Collide cantonal (federal .payment .continues) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨⟨rfl, by decide, rfl, by decide⟩, ?_⟩, .issuePermit, rfl, ?_⟩
  · simp [cantonal, witness]
  · intro e he h
    simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact Bool.noConfusion h
    · exact Bool.noConfusion h
    · exact TimeReading.noConfusion h.1
  · intro h
    exact absurd (h rfl).2 (by decide)

/-- The witness in words: the investor was allotted the land by a final ruling and asks for the building permit with everything in order, the fee for the
land paid and the development fee partly paid under an instalment contract. The cantonal law takes the contract in place of proof of payment, so the
permit may be issued. The federal law forbids issuing it to this person until he proves that he has paid the fee. Neither law
gives way to the other in its text. -/
theorem conflict : GenuineConflict cantonal (federal .payment .continues) :=
  ⟨witness, collide, unsettled .payment .continues⟩

/-- The reading not taken: if an instalment contract were itself 'dokaz da je platilo', the permit would meet both laws. -/
theorem no_collision_if_contract_is_proof (t : TimeReading) (s : Request) : ¬ Collide cantonal (federal .contract t) s := by
  intro ⟨hc, _, d, _, hn⟩
  exact hn fun _ => ⟨hc.1.2.1, Or.inr hc.1.2.2.1⟩

/-- If the rule ended when the ZSP began to apply, no request made since then falls under both. -/
theorem no_collision_if_ended (r : ProofReading) (s : Request) (h : zspApplies ≤ s.requestedOn) :
    ¬ Collide cantonal (federal r .ended) s :=
  not_collide_of_defeated_right ⟨zspException .ended, by simp [federal], rfl, h⟩

/-- An investor who was not allotted town building land is outside the federal rule. -/
theorem no_collision_without_allotment (r : ProofReading) (t : TimeReading) (s : Request) (h : s.allotted = false) :
    ¬ Collide cantonal (federal r t) s := by
  intro ⟨_, hf, _⟩
  have := hf.1.1
  rw [h] at this
  exact Bool.noConfusion this

/-- Once the whole fee is paid, nothing collides. -/
theorem no_collision_when_paid (t : TimeReading) (s : Request) (h : s.developmentFee ≤ s.developmentPaid) :
    ¬ Collide cantonal (federal .payment t) s := by
  intro ⟨hc, _, d, _, hn⟩
  exact hn fun _ => ⟨hc.1.2.1, h⟩

end BihLaw.Findings.Bih2073
