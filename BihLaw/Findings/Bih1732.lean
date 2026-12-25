import BihLaw.Defeasible

/-!
# BIH-1732: a copy of the travel document of a non-resident account holder: only in citizenship proceedings or where a law expressly prescribes it (state Zakon o putnim ispravama čl. 2 st. 3), and required by the FBiH rulebook on tax identification numbers (čl. 41 st. 3)

* State Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97 … 60/13) čl. 2 st. 3 (inserted by 60/13): 'Kopija
  putne isprave može se tražiti samo u postupku revizije državljanstva, prestanka državljanstva i u drugim slučajevima kada je to izričito
  zakonom propisano.' Čl. 25b st. 1 tač. 3 fines whoever 'protivno članu 2. stav 3. ovog zakona traži kopiju putne isprave od
  državljanina Bosne i Hercegovine'.
* FBiH Pravilnik o dodjeljivanju identifikacionih brojeva, registraciji i identifikaciji i evidencijama poreznih obveznika (Službene
  novine Federacije BiH 69/17 … 35/26) čl. 41 st. 3: 'Nerezidento fizičko lice iz stava (1) ovog člana dostavlja nadležnoj
  organizacionoj jedinici Porezne uprave Obrazac EB – 506 i kopija putne isprave.' St. 1: 'nerezidentnih fizičkih lica koji imaju
  otvoren račun kod banke, a nisu lica iz člana 16. ovog pravilnika'. Čl. 2 tač. h: a non-resident is a person whose residence 'ne nalazi
  na teritoriji Bosne i Hercegovine', whatever the citizenship.

Formalized in MH-1269. The parallel finding on identity cards is BIH-1699; the reading is the same.

**Both govern.** A citizen of BiH living in Austria is a non-resident of the rulebook. The state law protects a citizen against whoever
asks, with no exception for entity bodies. A rule that a document must be delivered to the Tax Administration is a demand for it.

**No law prescribes the copy.** Searched in `corpus/`: every provision of the state and FBiH laws that names a copy near a travel or
identification document, and every FBiH law that names a travel document. The FBiH Zakon o Poreznoj upravi lets the Administration
ask for documents to be produced (čl. 7, 8, 14), leaves the application form to a bylaw (čl. 16 st. 2) and names no travel document; the rulebook rests on
its general clause (čl. 95 st. 1). The laws on income and profit tax name none either. The state law on money laundering (čl. 15 st. 14) has obliged entities copy their clients'
documents, here the bank, not the Tax Administration. The FBiH law on foreign exchange (47/10, 35/26;
read in MH-1856) names no copy of a document: the bank establishes the client's identity (čl. 33 st. 1).

**The way out.** The state law governs the travel documents it regulates. A citizen who also holds a foreign one can deliver a copy
of that (`apart_with_foreign_document`); the witness has none. For foreigners nothing collides (`apart_for_foreigner`).

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih1732

open BihLaw

/-- A natural person whose travel document an authority deals with. -/
structure Person where
  /-- a citizen of BiH -/
  citizen : Bool
  /-- no residence in Bosnia and Herzegovina (rulebook čl. 2 tač. h) -/
  nonResident : Bool
  /-- has an account with a bank (čl. 41 st. 1) -/
  hasAccount : Bool
  /-- a person of čl. 16, who gets a taxpayer's number -/
  ofArticle16 : Bool
  /-- also holds a travel document of another state -/
  hasForeignDocument : Bool
  /-- the procedure is one of revision or cessation of citizenship -/
  citizenshipProcedure : Bool
  /-- a law expressly prescribes the copy for the procedure -/
  prescribedByLaw : Bool
  deriving Repr

/-- The copy the authority requires. -/
inductive Demand where
  /-- of the travel document issued under the state law -/
  | bihDocumentCopy
  /-- of a travel document of another state -/
  | foreignDocumentCopy
  | noCopy
  deriving Repr, DecidableEq

/-- Travel documents law čl. 2 st. 3 with čl. 25b st. 1 tač. 3 (quoted above). Condition encoded: the person asked is a citizen of BiH.
Compliant: no copy of the document is required, except in a citizenship procedure or where a law expressly prescribes it. -/
def noCopyOfDocument : Norm Person Demand :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 2 st. 3" }
    scope := fun s => s.citizen = true
    deontic := .duty fun s c =>
      c = .bihDocumentCopy → (s.citizenshipProcedure = true ∨ s.prescribedByLaw = true) }

/-- Rulebook čl. 41 st. 3 with st. 1 (quoted above). Conditions encoded: a non-resident natural person with a bank account who is not a
person of čl. 16. Compliant: a copy of a travel document the person holds is required; for a citizen of BiH that is the one of BiH or a
foreign one, for others the foreign one. -/
def copyForRecord : Norm Person Demand :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o dodjeljivanju identifikacionih brojeva, registraciji i identifikaciji i evidencijama poreznih obveznika na teritoriji Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 69/17, 17/18, 32/20, 89/22, 36/24, 27/25, 79/25, 19/26, 35/26",
        article := "čl. 41 st. 3" }
    scope := fun s => s.nonResident = true ∧ s.hasAccount = true ∧ s.ofArticle16 = false
    deontic := .duty fun s c =>
      (c = .bihDocumentCopy ∧ s.citizen = true) ∨ (c = .foreignDocumentCopy ∧ s.hasForeignDocument = true) }

/-- A citizen of BiH living in Austria, with a bank account in the Federation and only the passport of BiH; no citizenship procedure, and
no law prescribes the copy. -/
def emigrant : Person := ⟨true, true, true, false, false, false, false⟩

/-- The witness in words: the rulebook has the Tax Administration take a copy of the emigrant's travel document, and the only one there is
is that of BiH; the state law forbids asking a citizen for it here. No demand honours both. -/
theorem conflict : GenuineConflict noCopyOfDocument copyForRecord := by
  refine ⟨emigrant, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [noCopyOfDocument, copyForRecord]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  rcases h2 with ⟨h2, _⟩ | ⟨_, h2⟩
  · rcases h1 h2 with h | h <;> cases h
  · cases h2

/-- Control: a holder of a foreign travel document can be asked for a copy of that one. -/
theorem apart_with_foreign_document (s : Person) (h : s.hasForeignDocument = true) :
    ¬ Collide noCopyOfDocument copyForRecord s :=
  fun ⟨_, _, hc⟩ => hc .foreignDocumentCopy ⟨fun h' => Demand.noConfusion h', Or.inr ⟨rfl, h⟩⟩

/-- Control: the state law does not protect foreigners here. -/
theorem apart_for_foreigner (s : Person) (h : s.citizen = false) :
    ¬ Collide noCopyOfDocument copyForRecord s :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1)

end BihLaw.Findings.Bih1732
