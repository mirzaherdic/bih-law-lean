import BihLaw.Defects

/-!
# BIH-1945, second formalization (MH-1746): a certificate of residence in Brčko from a resident of the Federation

Written without sight of the first module, from the claim in MH-1746 and the texts in `corpus/`: Zakon o državljanstvu Federacije
(34/16), whole; the rulebook on entering the citizenship of the Federation (85/16, 38/22, 26/25) čl. 11, 63–67; the state Zakon o
prebivalištu i boravištu (32/01, 56/08, 58/15) čl. 1–15, 21, 22, 26.

**The duty**: law čl. 34 st. 1: "Zahtjev za sticanje i promjenu državljanstva Federacije iz člana 28. st. (1), (2) i (5) ovog zakona
podnosi se Federalnom ministarstvu putem nadležnog organa Brčko Distrikta BiH. Zahtjev sadrži izjavu o izboru … ili izjavu o promjeni …
i prilaže se uvjerenje o državljanstvu Bosne i Hercegovine ili ovjerena kopija putne isprave Bosne i Hercegovine, ovjerena kopija
lične karte i potvrda o prebivalištu u Brčko Distriktu BiH."

**Who applies**: čl. 28 st. 5: "Lice koje ima prebivalište u Federaciji i kojem je činjenica državljanstva Bosne i Hercegovine upisana u
matičnu knjigu rođenih ili matičnu knjigu državljana u Brčko Distriktu BiH, a nema izabrano entitetsko državljanstvo, stiče
državljanstvo Federacije ako podnese zahtjev za sticanje tog državljanstva." St. 1 and 2 are for persons with residence in Brčko.

**What makes a certificate possible** (state law): čl. 3 tač. 7: "Pod prebivalištem smatra se opština ili distrikt u kojem se državljanin
nastani s namjerom da tamo stalno živi"; čl. 4 st. 4: "Državljani mogu prijaviti samo jedno prebivalište na teritoriji Bosne i
Hercegovine"; čl. 5 st. 1: in Brčko its own body registers it; čl. 8b st. 1 and 3: the earlier residence is deregistered before the new one is
registered, and a certified copy of the form is proof of the registration; čl. 14a: certificates of the facts in the records. A
certificate can state only what the records hold, so one of residence in Brčko exists only for a person registered there.

**Readings.**

* *The list.* A or B, C **and** D: the choice is between the certificate of citizenship and the passport. Rulebook čl. 65 st. 1 has the same
  list with that choice inside one item (tač. b) and the proof of residence as an item of its own (tač. d). On the reading not
  taken, A **or** (B, C and D), the certificate of citizenship alone would do and the duty could be met
  (`meetable_if_alternative`); but then an applicant under st. 1 or 2 would prove nothing of the residence that is their condition.
* *The three paragraphs.* čl. 34 st. 1 names st. 5 and asks the same of all three. The rulebook's own list for st. 5 (čl. 65 st. 2 tač. c:
  "dokaz o prebivalištu u Federaciji") leaves the Brčko certificate out and asks for the opposite one; a bylaw cannot take a condition
  out of its law, so it is no exception here (`meetable_as_rulebook` proves its version can be met).
* *Residence now or earlier.* The words fit the present residence. The model is generous and also counts a certificate of a residence once
  registered in Brčko; the witness never had one.
* *Moving to Brčko* does not comply: the person then no longer has residence in the Federation and falls under st. 1.
-/

namespace BihLaw.Findings.Bih1945CrossCheck

/-- Where a citizen's residence is registered. One place at a time (state law čl. 4 st. 4), so a single value. -/
inductive Place where
  /-- a municipality of the Federation -/
  | federation
  | srpska
  | brcko
  /-- none in Bosnia and Herzegovina (čl. 9) -/
  | none
  deriving DecidableEq

inductive EntityCitizenship where
  | undeclared
  | federation
  | srpska
  deriving DecidableEq

/-- A citizen of Bosnia and Herzegovina who asks for the citizenship of the Federation. -/
structure Applicant where
  residence : Place
  earlierResidences : List Place
  entity : EntityCitizenship
  /-- the citizenship of BiH is entered in the birth register or the register of citizens in Brčko -/
  enteredInBrcko : Bool

/-- čl. 28 st. 1: no entity citizenship declared, residence in Brčko. -/
def Par1 (s : Applicant) : Prop := s.entity = .undeclared ∧ s.residence = .brcko

/-- čl. 28 st. 2: a citizen of Republika Srpska, residence in Brčko. -/
def Par2 (s : Applicant) : Prop := s.entity = .srpska ∧ s.residence = .brcko

/-- čl. 28 st. 5: residence in the Federation, entered in Brčko, no entity citizenship chosen. -/
def Par5 (s : Applicant) : Prop :=
  s.residence = .federation ∧ s.enteredInBrcko = true ∧ s.entity = .undeclared

/-- What is enclosed with the request. -/
structure Enclosures where
  statement : Bool
  citizenshipCertificate : Bool
  passportCopy : Bool
  identityCardCopy : Bool
  /-- the places for which a certificate of residence is enclosed -/
  residenceCertificates : List Place

/-- A certificate of residence states what the records hold or held (state law čl. 8b st. 3, 14a). -/
def Issuable (s : Applicant) (p : Place) : Prop := p = s.residence ∨ p ∈ s.earlierResidences

/-- Only certificates that can be issued to the applicant are enclosed. -/
def Genuine (s : Applicant) (c : Enclosures) : Prop := ∀ p ∈ c.residenceCertificates, Issuable s p

/-- čl. 34 st. 1 with čl. 28 st. 1, 2 and 5. In force 5. 5. 2016. -/
def request : Norm Applicant Enclosures :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 34/16"
        article := "čl. 34 st. 1; čl. 28 st. 5" }
    enacted := 20160505
    scope := fun s => Par1 s ∨ Par2 s ∨ Par5 s
    deontic := .duty fun s c => Genuine s c ∧ c.statement = true ∧
      (c.citizenshipCertificate = true ∨ c.passportCopy = true) ∧ c.identityCardCopy = true ∧
      Place.brcko ∈ c.residenceCertificates }

/-- Every applicant under st. 5 who was never registered in Brčko is a case. -/
theorem impossibleAt_par5 (s : Applicant) (h : Par5 s) (hn : Place.brcko ∉ s.earlierResidences) :
    ImpossibleDutyAt request s := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr h)), ?_⟩
  intro c ⟨hg, _, _, _, hb⟩
  rcases hg _ hb with he | he
  · exact Place.noConfusion (he.trans h.1)
  · exact hn he

/-- A person always resident in Tuzla, entered as a citizen of BiH in the registers of Brčko, with no entity citizenship. -/
def witness : Applicant := ⟨.federation, [], .undeclared, true⟩

/-- **Law čl. 34 st. 1 for a request under čl. 28 st. 5.** The law asks for a certificate of residence in Brčko from a person whose
residence must be in the Federation and who can have only one; no body can issue it, so no request complies. -/
theorem defect : ImpossibleDuty request :=
  ⟨witness, impossibleAt_par5 witness ⟨rfl, rfl, rfl⟩ (by intro h; cases h)⟩

/-! ## Controls -/

/-- For applicants under st. 1 and 2 the duty can be met. -/
theorem meetable_par1_par2 (s : Applicant) (h : Par1 s ∨ Par2 s) : ¬ ImpossibleDutyAt request s := by
  have hr : s.residence = .brcko := h.elim (·.2) (·.2)
  intro hi
  refine hi.2 ⟨true, true, false, true, [.brcko]⟩ ⟨?_, rfl, Or.inl rfl, rfl, List.Mem.head _⟩
  intro p hp
  exact Or.inl ((List.mem_singleton.mp hp).trans hr.symm)

/-- The list as rulebook čl. 65 has it: proof of residence in the Federation under st. 5, in Brčko otherwise. -/
def asRulebook : Norm Applicant Enclosures :=
  { request with
    deontic := .duty fun s c => Genuine s c ∧ c.statement = true ∧
      (c.citizenshipCertificate = true ∨ c.passportCopy = true) ∧ c.identityCardCopy = true ∧
      s.residence ∈ c.residenceCertificates }

theorem meetable_as_rulebook : ¬ ImpossibleDuty asRulebook :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨⟨true, true, false, true, [s.residence]⟩,
      fun _ hp => Or.inl (List.mem_singleton.mp hp), rfl, Or.inl rfl, rfl, List.Mem.head _⟩

/-- The reading not taken: the certificate of citizenship alone, or all the rest. -/
def alternative : Norm Applicant Enclosures :=
  { request with
    deontic := .duty fun s c => Genuine s c ∧ c.statement = true ∧
      (c.citizenshipCertificate = true ∨
        (c.passportCopy = true ∧ c.identityCardCopy = true ∧ Place.brcko ∈ c.residenceCertificates)) }

theorem meetable_if_alternative : ¬ ImpossibleDuty alternative :=
  not_impossibleDuty_of_meetable rfl fun _ _ =>
    ⟨⟨true, true, false, false, []⟩, (fun _ hp => by cases hp), rfl, Or.inl rfl⟩

end BihLaw.Findings.Bih1945CrossCheck
