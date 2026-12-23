import BihLaw.Defects

/-!
# BIH-0903: the craftsman's decision on entry in the court register (Zeničko-dobojski kanton), and the part shared with BIH-0904 to BIH-0907

Five cantonal building laws oblige the contractor ('izvođač') to have on the building site the 'rješenje o upisu u sudski
registar', and let a natural person registered for the activity be the contractor. This module holds what the five share: who is
entered in which register, which decision each can obtain, and what keeping the document means. BIH-0904 (Kanton Sarajevo),
BIH-0905 (Županija Zapadnohercegovačka), BIH-0906 (Tuzlanski kanton) and BIH-0907 (Hercegovačko-neretvanska županija) import it.
Formalized in MH-846.

**Who enters the court register.** Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine (Službene novine
Federacije BiH 27/05, 68/05, 43/09, 63/14, 85/21), čl. 3 tač. 9: 'Subjekt upisa - poslovni subjekt, odnosno pravno lice čiji je
upis obavezan po ovom zakonu. To je privredno društvo …, javno preduzeće, zadruga ili zadružni savez i drugo pravno lice …
Subjekti upisa, u smislu ovog zakona, su i subjekti čiji je upis određen posebnim zakonom Federacije.' čl. 5 st. 2 lists forms of
companies, institutions, associations and cooperatives 'i drugi subjekti određeni posebnim zakonom'; čl. 6 adds 'pravna lica ili
ustanove čiji je upis u sudski registar određen posebnim zakonom' and 'pravnih lica za koje je zakonom kantona predviđeno'.

**The special law on craftsmen.** Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (Službene novine
Federacije BiH 75/21), čl. 2 tač. b: 'obrtnik je fizičko lice koje obavlja djelatnost u svoje ime i za svoj račun'; tač. c: the
Obrtni registar, run by the federal Ministry, holds the data on craftsmen and persons in related activities, 'čiji upis je obavezan
u skladu sa ovim zakonom'; čl. 12 st. 1 and 3: the decision approving the craft is made by 'nadležni organ' (tač. h: the municipal
or city organ), which 'izdaje kroz Obrtni registar'. It orders no entry of a craftsman in the court register.

**The reading.** 'Sudski registar' is the register the courts keep under the first law (`Reading.literal`). The Federation's
legislation keeps the two decisions apart: Zakon o Poreznoj upravi Federacije Bosne i Hercegovine čl. 16 asks a legal person for the
'rješenje o sudskoj registraciji' and a 'fizičko lice - preduzetnik' for the 'rješenje o registraciji izdato od nadležnih gradskih i
općinskih organa'. The duty can be met on either looser reading (`meetable`): that any decision registering the contractor for the
activity is enough, or that the item binds only contractors who are subjects of entry in the court register. The words of the five
acts carry neither; the findings rest on the literal reading.
-/

namespace BihLaw.Findings.Bih0903

open BihLaw

/-- The legal standing of a person, as far as the two registration laws distinguish it. -/
inductive Status where
  /-- a company, public enterprise, cooperative, institution or other legal person entered under čl. 3, 5 and 6 of the law on
  registration -/
  | legalPerson
  /-- 'obrtnik' (crafts law, čl. 2 tač. b) -/
  | craftsman
  /-- a natural person in a 'srodna djelatnost' (crafts law, čl. 2 tač. f) -/
  | relatedActivity
  /-- a natural person who carries on no registered activity -/
  | privatePerson
  deriving DecidableEq

def Status.Natural (t : Status) : Prop := t ≠ .legalPerson

inductive Register where
  /-- the court register ('sudski registar') -/
  | court
  /-- the Obrtni registar -/
  | crafts
  deriving DecidableEq

/-- The register in which the crafts law orders the entry of a person (čl. 2 tač. c; čl. 12 st. 3 for craftsmen; čl. 38
st. 3 for related activities: 'odobrenje koje izdaje nadležni organ i upisuje ga u Obrtni registar'). -/
inductive CraftsLawOrders : Status → Register → Prop
  | craftsman : CraftsLawOrders .craftsman .crafts
  | relatedActivity : CraftsLawOrders .relatedActivity .crafts

/-- Subjects of entry in the court register: legal persons (čl. 3 tač. 9, first two sentences; čl. 5 st. 2; čl. 6), and subjects
whose entry there a special law of the Federation orders (čl. 3 tač. 9, last sentence). For natural persons in business the special
law is the crafts law. -/
inductive CourtEntry : Status → Prop
  | legalPerson : CourtEntry .legalPerson
  | bySpecialLaw {t : Status} (h : CraftsLawOrders t .court) : CourtEntry t

/-- No provision enters in the court register a person the crafts law enters in the Obrtni registar: such a person is no legal
person, and the special law names the other register. -/
theorem crafts_no_courtEntry {t : Status} (h : CraftsLawOrders t .crafts) : ¬ CourtEntry t := by
  intro hc
  cases hc with
  | legalPerson => cases h
  | bySpecialLaw hs => cases hs

/-- Registered in the register the law prescribes for the person. -/
def Registered (t : Status) : Prop := CourtEntry t ∨ CraftsLawOrders t .crafts

structure Person where
  id : Nat
  status : Status

/-- A registration decision: the register it orders the entry in, and the person entered. -/
structure Decision where
  register : Register
  holder : Person

/-- The decision can exist: the court decides on entry in the court register for subjects of that entry, the municipal or city organ
issues through the Obrtni registar decisions for those the crafts law enters there. -/
def Decision.Obtainable (d : Decision) : Prop :=
  match d.register with
  | .court => CourtEntry d.holder.status
  | .crafts => CraftsLawOrders d.holder.status .crafts

/-- What is built, in the terms of the five acts. -/
inductive Works where
  /-- a residential or residential-commercial building -/
  | residential
  /-- an auxiliary building ('pomoćni objekat') -/
  | auxiliary
  /-- works the act lists as needing no building permit (ZDK čl. 114, KS čl. 69, ŽZH čl. 44) -/
  | listedWithoutPermit
  /-- craft works done as a subcontractor under a contract -/
  | craftSubcontract
  | other
  deriving DecidableEq

/-- A person building on a site. -/
structure Situation where
  contractor : Person
  /-- the registration covers building ('registrovano za obavljanje te djelatnosti') -/
  forBuilding : Bool
  works : Works
  /-- 'bruto razvijena površina', m2 -/
  grossArea : Nat
  /-- 'korisna površina', m2 -/
  usefulArea : Nat
  /-- the person is the investor and builds for own needs -/
  ownNeeds : Bool
  /-- the person has the schooling, experience and examination the act asks of a self-builder (ŽZH čl. 24 st. 4) -/
  qualified : Bool

/-- The contractor of the acts: a legal or natural person registered for building; a natural person within the works the act opens
to natural persons. -/
def Contractor (naturalMay : Situation → Prop) (s : Situation) : Prop :=
  Registered s.contractor.status ∧ s.forBuilding = true ∧ (s.contractor.status.Natural → naturalMay s)

inductive Reading where
  /-- the decision of the court on entry in the court register; every contractor owes it -/
  | literal
  /-- any decision registering the contractor for the activity -/
  | anyRegistration
  /-- the court's decision, owed only by contractors who are subjects of entry in the court register -/
  | courtSubjectsOnly
  deriving DecidableEq

/-- The contractor keeps on site the decisions `kept`: each can exist, and one of them is the contractor's own and the one the item
asks for. A decision on entry of a company the craftsman founds is the company's, not the contractor's. -/
def Keeps (r : Reading) (s : Situation) (kept : List Decision) : Prop :=
  (∀ d ∈ kept, d.Obtainable) ∧
  match r with
  | .literal => ∃ d ∈ kept, d.holder = s.contractor ∧ d.register = .court
  | .anyRegistration => ∃ d ∈ kept, d.holder = s.contractor
  | .courtSubjectsOnly => CourtEntry s.contractor.status → ∃ d ∈ kept, d.holder = s.contractor ∧ d.register = .court

/-- No craftsman can keep the document of the literal reading. -/
theorem craftsman_cannot_keep {s : Situation} (h : s.contractor.status = .craftsman) (kept : List Decision) :
    ¬ Keeps .literal s kept := by
  intro ⟨hall, d, hd, hholder, hreg⟩
  have ho := hall d hd
  unfold Decision.Obtainable at ho
  rw [hreg, hholder, h] at ho
  exact crafts_no_courtEntry .craftsman ho

/-- A subject of entry in the court register can keep it, on every reading. -/
theorem courtSubject_can_keep (r : Reading) {s : Situation} (h : CourtEntry s.contractor.status) :
    ∃ kept, Keeps r s kept := by
  refine ⟨[⟨.court, s.contractor⟩], ?_, ?_⟩
  · intro d hd
    cases List.mem_singleton.1 hd
    exact h
  · cases r
    · exact ⟨_, List.mem_singleton.2 rfl, rfl, rfl⟩
    · exact ⟨_, List.mem_singleton.2 rfl, rfl⟩
    · exact fun _ => ⟨_, List.mem_singleton.2 rfl, rfl, rfl⟩

/-- On the looser readings every registered contractor can keep it. -/
theorem registered_can_keep {r : Reading} (hr : r ≠ .literal) {s : Situation} (h : Registered s.contractor.status) :
    ∃ kept, Keeps r s kept := by
  cases h with
  | inl h => exact courtSubject_can_keep r h
  | inr h =>
    cases r with
    | literal => exact absurd rfl hr
    | anyRegistration =>
      refine ⟨[⟨.crafts, s.contractor⟩], ?_, ⟨_, List.mem_singleton.2 rfl, rfl⟩⟩
      intro d hd
      cases List.mem_singleton.1 hd
      exact h
    | courtSubjectsOnly =>
      refine ⟨[], ⟨fun d hd => (List.not_mem_nil d hd).elim, fun hc => ?_⟩⟩
      exact absurd hc (crafts_no_courtEntry h)

/-- A craftsman whose registration covers building, building a dwelling house of the given area for a client. -/
def craftsmanBuilding (area : Nat) : Situation :=
  { contractor := ⟨1, .craftsman⟩, forBuilding := true, works := .residential, grossArea := area, usefulArea := area,
    ownNeeds := false, qualified := false }

/-! ## Zeničko-dobojski kanton -/

def src : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article := "čl. 132 tač. a" }

/-- čl. 99 st. 3: 'Građenjem građevina mogu se baviti fizička lica registrovana za obavljanje te djelatnosti, i to za stambene i
stambeno-poslovne objekte bruto razvijene površine do 400 m2 i za građevine i zahvate u prostoru iz člana 114. ovog zakona.' -/
def naturalMay (s : Situation) : Prop :=
  (s.works = .residential ∧ s.grossArea ≤ 400) ∨ s.works = .listedWithoutPermit

/-- čl. 132: 'Izvođač na gradilištu mora imati sljedeću dokumentaciju: a) rješenje o upisu u sudski registar, …'.

Conditions encoded: the 'izvođač' of čl. 99 st. 1 ('pravno i fizičko lice registrovano za obavljanje te djelatnosti'), a natural
person within čl. 99 st. 3. The extra condition of st. 2 on legal persons (an engineer employed) is not modelled: it is not a
condition of the document and does not touch natural persons. No exception is written: an investor who builds the works of čl. 114
himself (čl. 99 st. 4) is not a registered contractor. -/
def siteDocument (r : Reading) : Norm Situation (List Decision) :=
  { source := src
    scope := Contractor naturalMay
    deontic := .duty (Keeps r) }

/-- The duty governs a craftsman building a house of 300 m2 in Zenica for a client (čl. 99 st. 1 and 3), and nothing the craftsman
can keep on site meets it: the court makes no decision on the entry of a craftsman. -/
theorem defect : ImpossibleDuty (siteDocument .literal) := by
  refine (impossibleDuty_iff (n := siteDocument .literal) rfl).2 ⟨craftsmanBuilding 300, ⟨?_, ?_⟩, ?_⟩
  · exact ⟨.inr .craftsman, rfl, fun _ => .inl ⟨rfl, by decide⟩⟩
  · intro e he
    cases he
  · exact craftsman_cannot_keep rfl

/-- Control: on either looser reading every contractor the duty governs can meet it. -/
theorem meetable {r : Reading} (hr : r ≠ .literal) : ¬ ImpossibleDuty (siteDocument r) :=
  not_impossibleDuty_of_meetable (n := siteDocument r) rfl fun _ h => registered_can_keep hr h.1.1

end BihLaw.Findings.Bih0903
