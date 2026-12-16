import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0149: primary-level psychiatrists, physiatrists and dentists refer to secondary and tertiary institutions (Pravilnik o postupku ostvarivanja prava čl. 19 st. 3) vs access to hospital care only on the proposal of the registered team (ZZO čl. 35 st. 1)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation) and the Minister's Правилник о поступку
остваривања права на здравствену заштиту у Републици Српској (53/25 with 105/26 applied), adopted under
ZZO čl. 28 st. 3. Formalized in MH-128.

ZZO čl. 35 st. 1 gives the insured person access to hospital care in a contracted secondary or tertiary
institution in the Republic 'na prijedlog tima u kom je registrovan u zdravstvenoj ustanovi na primarnom
nivou zdravstvene zaštite', or, where referral to hospital is 'neodložno potrebno', on the proposal of the
emergency doctor or of a specialist of specialist-consultative care. The teams of registration are the family
medicine, paediatric and gynaecological teams (čl. 29 st. 1). Čl. 71 tač. 7 excludes from compulsory insurance
'korišćenje zdravstvene zaštite u suprotnosti sa načinom i uslovima za ostvarivanje prava na zdravstvenu
zaštitu koji je propisan ovim zakonom'. Read together: at the expense of compulsory insurance, hospital care is
reached only on one of those proposals.

The rulebook, which governs the procedure for exercising the right to health care at the expense of compulsory
insurance (čl. 1, čl. 2), sends the insured person to hospital treatment in a contracted institution 'на
основу упутнице изабраног доктора медицине' (čl. 19 st. 1), or, where urgent, of the emergency doctor or the
specialist of specialist-consultative care (st. 2), and adds in st. 3 that a specialist of
psychiatry/neuropsychiatry, a specialist of physical medicine and rehabilitation and a doctor of dentistry
employed in a contracted primary-level institution 'може осигурано лице упутити, односно издати упутницу за
здравствену установу секундарног или терцијарног нивоа здравствене заштите са којом Фонд има закључен уговор'.

Modelling choices.
* Situation: an insured person seeking hospital care in an institution, with the facts both articles make
  conditions: the institution's level, whether it is in the Republic and contracted, who issued the referral
  (proposal), whether that doctor works in a contracted primary-level institution, and whether the referral
  is urgently needed.
* Conduct: whether the insured person is admitted to that hospital care at the expense of compulsory
  insurance on the referral.
* The rulebook's referral is read as opening access at the expense of compulsory insurance: it is a rulebook
  on exercising that right (čl. 1, 2), the referral goes to a contracted institution, and its čl. 19 st. 1 uses
  the same referral as the way into hospital treatment. On the other reading (st. 3 only restates the
  health-system permission of the RS Zakon o zdravstvenoj zaštiti čl. 151 st. 3 and opens no insurance
  coverage) there is no collision; ZZO čl. 12 applies that law only to matters ZZO does not regulate, and ZZO
  čl. 35 regulates access at the expense of insurance. This doubt is left for the cross-check.
* The primary-level psychiatrist is neither the registered team (ZZO čl. 29 st. 1) nor a specialist of
  specialist-consultative care, which is provided at the secondary and tertiary level (ZZO čl. 32 st. 2).
  The dentist is not used: ZZO čl. 34 st. 1 gives dental care on the proposal of the registered dentist.
* Neither text has a priority clause; the rulebook cites the ZZO generally (čl. 2) and says nothing about
  derogating from čl. 35. 67/26 replaced čl. 35 after the rulebook (53/25); the rulebook's amendment 105/26
  came after 67/26 and left čl. 19 unchanged. Both govern on the witness's date.
-/

namespace BihLaw.Findings.Bih0149

/-- Who issued the referral (the proposal). -/
inductive Referrer where
  /-- A doctor of the team the insured person is registered with at the primary level (ZZO čl. 29 st. 1). -/
  | registeredTeam
  /-- A doctor of the emergency medical service. -/
  | emergencyDoctor
  /-- A specialist of specialist-consultative care (secondary or tertiary level, ZZO čl. 32 st. 2). -/
  | consultativeSpecialist
  /-- A specialist of psychiatry/neuropsychiatry at the primary level (rulebook čl. 19 st. 3). -/
  | primaryPsychiatrist
  /-- A specialist of physical medicine and rehabilitation at the primary level. -/
  | primaryPhysiatrist
  /-- A doctor of dentistry at the primary level. -/
  | primaryDentist
  /-- Anyone else. -/
  | other
  deriving Repr, DecidableEq

/-- The level of the institution the referral is for. -/
inductive Level where
  | primary
  | secondary
  | tertiary
  deriving Repr, DecidableEq

/-- An insured person referred to hospital care. -/
structure Case where
  /-- The level of the institution the person is referred to. -/
  level : Level
  /-- The institution is in the Republic. -/
  inRepublic : Bool
  /-- The Fund has a contract with the institution (ZZO čl. 28 st. 2, čl. 35 st. 1; rulebook čl. 19). -/
  contracted : Bool
  /-- Who issued the referral. -/
  referrer : Referrer
  /-- The referring doctor is employed in a primary-level institution the Fund has a contract with
  (rulebook čl. 19 st. 3). -/
  referrerInContractedPrimary : Bool
  /-- Referral to hospital treatment is urgently needed ('neodložno potrebno', ZZO čl. 35 st. 1). -/
  urgent : Bool
  deriving Repr

/-- Conduct: the insured person is admitted to the hospital care at the expense of compulsory insurance on
the referral. -/
abbrev Admitted := Bool

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку остваривања права на здравствену заштиту у Републици Српској",
    gazette := "Službeni glasnik Republike Srpske 53/25, 105/26", article }

/-- The referral is a proposal ZZO čl. 35 st. 1 accepts. -/
def lawfulProposal (s : Case) : Prop :=
  s.referrer = .registeredTeam ∨
    (s.urgent = true ∧ (s.referrer = .emergencyDoctor ∨ s.referrer = .consultativeSpecialist))

/-- ZZO čl. 35 st. 1: "Osigurano lice pristup bolničkoj zdravstvenoj zaštiti ostvaruje u zdravstvenoj
ustanovi na sekundarnom i tercijarnom nivou zdravstvene zaštite u Republici sa kojom je Fond zaključio ugovor
u skladu sa ovim zakonom na prijedlog tima u kom je registrovan u zdravstvenoj ustanovi na primarnom nivou
zdravstvene zaštite ili ukoliko je upućivanje na bolničko liječenje neodložno potrebno na prijedlog doktora
medicine iz službe hitne medicinske pomoći ili prijedlog doktora medicine specijaliste iz
specijalističko-konsultativne zdravstvene zaštite." With čl. 71 tač. 7: "Osiguranim licima u okviru obaveznog
zdravstvenog osiguranja ne obezbjeđuje se zdravstvena zaštita koja obuhvata sljedeće: … korišćenje zdravstvene
zaštite u suprotnosti sa načinom i uslovima za ostvarivanje prava na zdravstvenu zaštitu koji je propisan ovim
zakonom …".

Conditions encoded: hospital care in a secondary or tertiary institution in the Republic under contract.
Compliant: admission at the expense of insurance only on the proposal of the registered team, or, where
urgent, of the emergency doctor or the specialist of specialist-consultative care. -/
def hospitalAccess : Norm Case Admitted :=
  { source := zzoSource "čl. 35 st. 1, čl. 71 tač. 7"
    scope := fun s => (s.level = .secondary ∨ s.level = .tertiary) ∧ s.inRepublic = true ∧
      s.contracted = true
    deontic := .duty fun s a => a = true → lawfulProposal s }

/-- Rulebook čl. 19 st. 3: "Доктор медицине специјалиста психијатрије/неуропсихијатрије, доктор медицине
специјалиста физикалне медицине и рехабилитације и доктор стоматологије запослен у здравственој установи на
примарном нивоу здравствене заштите са којом Фонд има закључен уговор може осигурано лице упутити, односно
издати упутницу за здравствену установу секундарног или терцијарног нивоа здравствене заштите са којом Фонд
има закључен уговор." With čl. 2 (the right at the expense of compulsory insurance is exercised in a contracted
institution in the Republic) and čl. 19 st. 1 (hospital treatment on the basis of a referral).

Conditions encoded: the referrer is one of the three primary-level doctors, employed in a contracted
primary-level institution; the institution referred to is a contracted secondary or tertiary institution in
the Republic. Allowed: admission at the expense of insurance on that referral. -/
def primarySpecialistReferral : Norm Case Admitted :=
  { source := rulebookSource "čl. 19 st. 3, čl. 19 st. 1, čl. 2"
    scope := fun s =>
      (s.referrer = .primaryPsychiatrist ∨ s.referrer = .primaryPhysiatrist ∨
        s.referrer = .primaryDentist) ∧
      s.referrerInContractedPrimary = true ∧
      (s.level = .secondary ∨ s.level = .tertiary) ∧ s.inRepublic = true ∧ s.contracted = true
    deontic := .permission fun _ a => a = true }

/-- Witness: an insured person registered with a family medicine team is treated by the psychiatrist of the
community mental health centre of a contracted dom zdravlja, who refers them, with no urgency, to the
psychiatric ward of a contracted general hospital in the Republic. -/
def witness : Case :=
  { level := .secondary, inRepublic := true, contracted := true, referrer := .primaryPsychiatrist,
    referrerInContractedPrimary := true, urgent := false }

theorem collide : Collide primarySpecialistReferral hospitalAccess witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, Or.inl rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
    true, rfl, fun h => by
      have h' := h rfl
      simp [lawfulProposal, witness] at h'⟩

/-- The witness in words: a psychiatrist of a contracted primary-level institution refers an insured person,
not urgently, to a contracted secondary institution for hospital treatment. The rulebook allows the referral
and so the admission at the expense of compulsory insurance (čl. 19 st. 3 with st. 1 and čl. 2); ZZO čl. 35
st. 1 with čl. 71 tač. 7 gives access to that care only on the proposal of the registered team, which the
psychiatrist is not, the referral not being urgent. The rulebook is a bylaw of the law, neither yields to the
other, and specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict primarySpecialistReferral hospitalAccess :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A referral of the registered team collides with nothing here: the collision needs a referrer the law
does not name. -/
theorem no_collision_registered_team (s : Case) (h : s.referrer = .registeredTeam) :
    ¬ Collide primarySpecialistReferral hospitalAccess s := by
  intro ⟨_, _, a, _, hn⟩
  exact hn (fun _ => Or.inl h)

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Case) (ha : hospitalAccess.applies s)
    (hb : primarySpecialistReferral.applies s) :
    Prevails hospitalAccess primarySpecialistReferral s :=
  (superior_beats_posterior (a := hospitalAccess) (b := primarySpecialistReferral) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0149
