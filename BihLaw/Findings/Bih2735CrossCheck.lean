import BihLaw.Defeasible

/-!
# BIH-2735, cross-check (MH-2756): how long a ban on the activity may last for an air protection misdemeanour

Second formalization, made from the claim and the articles alone (`docs/method/cross-check.md`).

* FBiH Zakon o zaštiti zraka (72/24) čl. 78 st. 2: 'Za prekršaj iz stava (1) ovog člana obrtniku se može izreći i zaštitna
  mjera zabrane vršenja određene djelatnosti, a odgovornom licu da vrši određene poslove, za period koji nije kraći od 30 dana
  niti duži od šest mjeseci.' Čl. 75 ('Za prekršaje iz člana 74. … b) zabrana odgovornom licu da vrši određene dužnosti') and
  čl. 76 st. 3 give the same period for the responsible person of a legal person.
* FBiH Zakon o prekršajima (63/14, 19/25) čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva,
  djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi da bi
  dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u
  budućnosti. Zabrana kažnjenoj osobi da obavlja određene poslove može se izreći u trajanju od tri mjeseca do jedne godine,
  računajući od pravomoćnosti rješenja.'

**Who.** A craftsman is a natural person: Zakon o obrtu i srodnim djelatnostima čl. 2 tač. b ('obrtnik je fizičko lice …'), and
Zakon o prekršajima čl. 2 st. 6 knows only natural and legal persons. A legal person has its own rule (čl. 32 st. 4, up to six
months) and is outside the claim.

**Priority.** The air law is later (published 13. 9. 2024) and its conditions are strictly narrower. Against it stands čl. 113
st. 2 of the Zakon o prekršajima: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se
ovaj zakon.' But the air law has a sentence of its own, čl. 1 st. 2: 'U zaštiti i poboljšanju kvaliteta zraka primjenjuju se i
odredbe Zakona o zaštiti okoliša … i drugih propisa, osim ako ovim Zakonom nije drugačije propisano.' Whether it reaches the
penal provisions is not said. If it does, the later of the two clauses decides and the pair is settled (`settled_if_own_clause`);
if not, the rules point opposite ways (`conflict`).
-/

namespace BihLaw.Findings.Bih2735CrossCheck

/-- Whose misdemeanour it is. -/
inductive Offender where
  | craftsman
  /-- 'odgovorno lice': of a legal person, or as čl. 78 st. 2 also names it. -/
  | responsiblePerson
  | legalPerson
  deriving DecidableEq

/-- The article that lays the misdemeanour down. -/
inductive Offence where
  /-- Čl. 74 of the air law. -/
  | art74
  /-- Čl. 76 st. 1. -/
  | art76
  /-- Čl. 78 st. 1. -/
  | art78
  /-- A misdemeanour of any other regulation. -/
  | other
  deriving DecidableEq

/-- A court that finds an offender liable for a misdemeanour. The three lengths turn months into days for the period after the
decision becomes final ('računajući od pravomoćnosti rješenja'). -/
structure Situation where
  offender : Offender
  offence : Offence
  /-- Pollution by radioactive matter, industrial accidents, natural disasters or noise (air law čl. 1 st. 4). -/
  excludedPollution : Bool
  /-- Committed in practising the activity or duty (čl. 32 st. 3). -/
  inPractising : Bool
  /-- The court has found that going on could lead to new misdemeanours (čl. 32 st. 3). -/
  dangerFound : Bool
  /-- The responsible person abused the duty to commit it (čl. 32 st. 2; the air law says nothing else on this). -/
  dutyAbused : Bool
  threeMonths : Nat
  sixMonths : Nat
  oneYear : Nat
  h3 : 89 ≤ threeMonths ∧ threeMonths ≤ 92
  h6 : 181 ≤ sixMonths ∧ sixMonths ≤ 184
  h12 : 365 ≤ oneYear ∧ oneYear ≤ 366

/-- The ban the court imposes, in days; `none`: no ban. -/
abbrev Conduct := Option Nat

def airSource (article : String) : Source :=
  ⟨.fbih, .law, "Zakon o zaštiti zraka", "Službene novine Federacije BiH 72/24", article⟩

def miscSource : Source :=
  ⟨.fbih, .law, "Zakon o prekršajima", "Službene novine Federacije BiH 63/14, 19/25", "čl. 32 st. 3"⟩

/-- 'može se izreći … za period koji nije kraći od 30 dana niti duži od šest mjeseci': no ban, or one of that length. -/
def AirAllows (s : Situation) (c : Conduct) : Prop :=
  c = none ∨ ∃ d, c = some d ∧ 30 ≤ d ∧ d ≤ s.sixMonths

/-- A rule of the air law on the ban, for one offence and one kind of offender. In force on the eighth day after 13. 9. 2024. -/
def air (article : String) (o : Offence) (p : Offender) : Norm Situation Conduct where
  source := airSource article
  enacted := 20240921
  scope := fun s => s.offence = o ∧ s.offender = p ∧ s.excludedPollution = false
  deontic := .permission AirAllows

/-- Čl. 78 st. 2, the craftsman. -/
def craftsmanBan : Norm Situation Conduct := air "čl. 78 st. 2" .art78 .craftsman

/-- The conditions of čl. 32 st. 2 and 3 for any ban on a natural person. -/
def Conditions (s : Situation) : Prop :=
  s.inPractising = true ∧ s.dangerFound = true ∧ (s.offender = .responsiblePerson → s.dutyAbused = true)

/-- Čl. 32 st. 3 (with st. 2 for the responsible person): a ban on a natural person only on the conditions, and for three months
to one year. It governs every misdemeanour in the Federation; čl. 12 st. 2 binds the other laws to 'granicama koje određuje ovaj
zakon'. `overrides`: čl. 113 st. 2, quoted above. In force 14. 8. 2014; 19/25 left čl. 32 and 113 alone. -/
def misc : Norm Situation Conduct where
  source := miscSource
  enacted := 20140814
  scope := fun s => s.offender ≠ .legalPerson
  overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
  deontic := .duty fun s c => ∀ d, c = some d → Conditions s ∧ s.threeMonths ≤ d ∧ d ≤ s.oneYear

/-- A case with every condition of čl. 32 met, the decision final on 1 March 2026. -/
def caseOf (p : Offender) (o : Offence) : Situation :=
  ⟨p, o, false, true, true, true, 92, 184, 365, by decide, by decide, by decide⟩

/-- A craftsman services cooling equipment with ozone-depleting substances without the permit of čl. 47 (čl. 78 st. 1 tač. b). -/
def witness : Situation := caseOf .craftsman .art78

/-- The rules on priority point opposite ways: the air law is later (and narrower), the clause of čl. 113 st. 2 is against it. -/
theorem unsettled (article : String) (o : Offence) (p : Offender) :
    ¬ Settled (air article o p) misc ∧ ¬ Settled misc (air article o p) := by
  constructor
  · intro h
    exact h.2 .express (Or.inr ⟨by simp [misc, air, airSource], rfl, rfl⟩)
  · intro h
    exact h.2 .posterior ⟨rfl, rfl, by simp [misc, air, airSource, miscSource], by simp [misc], by simp [misc, air]⟩

/-- Whatever the court finds on the conditions of čl. 32, a ban of 45 days is allowed by the air law and is shorter than čl. 32
st. 3 lets any ban on a natural person be. -/
theorem collide_always (article : String) (o : Offence) (p : Offender) (hp : p ≠ .legalPerson) (s : Situation)
    (hs : (air article o p).scope s) : Collide (air article o p) misc s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl ?_, some 45,
    Or.inr ⟨45, rfl, by decide, ?_⟩, ?_⟩
  · intro h
    exact hp (hs.2.1.symm.trans h)
  · have := s.h6
    omega
  · intro h
    have h1 := (h 45 rfl).2.1
    have h2 := s.h3
    omega

/-- **The conflict.** The craftsman of the witness may be banned for 45 days under čl. 78 st. 2 of the air law; čl. 32 st. 3 of
the Zakon o prekršajima lets no ban on a natural person be shorter than three months. It rests on čl. 1 st. 2 of the air law not
being a clause of priority over the Zakon o prekršajima (`settled_if_own_clause`). -/
theorem conflict : GenuineConflict craftsmanBan misc :=
  ⟨witness, collide_always _ _ _ (by decide) witness ⟨rfl, rfl, rfl⟩, unsettled _ _ _⟩

/-- The same for the responsible person: čl. 75 with čl. 74. -/
theorem conflict_art75 : GenuineConflict (air "čl. 75" .art74 .responsiblePerson) misc :=
  ⟨caseOf .responsiblePerson .art74, collide_always _ _ _ (by decide) _ ⟨rfl, rfl, rfl⟩, unsettled _ _ _⟩

/-- And čl. 76 st. 3. -/
theorem conflict_art76 : GenuineConflict (air "čl. 76 st. 3" .art76 .responsiblePerson) misc :=
  ⟨caseOf .responsiblePerson .art76, collide_always _ _ _ (by decide) _ ⟨rfl, rfl, rfl⟩, unsettled _ _ _⟩

/-- A ban of four months honours both, so the laws clash only in the lengths one of them leaves out. -/
theorem shared_ban : AirAllows witness (some 120) ∧
    ∀ d, some 120 = some d → Conditions witness ∧ witness.threeMonths ≤ d ∧ d ≤ witness.oneYear := by
  refine ⟨Or.inr ⟨120, rfl, by decide, by decide⟩, ?_⟩
  intro d h
  cases h
  exact ⟨⟨rfl, rfl, by decide⟩, by decide, by decide⟩

/-! ## The readings the result depends on -/

/-- Čl. 1 st. 2 of the air law read as reaching its penal provisions, which st. 1 names as part of its subject ('te kaznene
odredbe'): other regulations apply 'osim ako ovim Zakonom nije drugačije propisano'. -/
def craftsmanBanOwnClause : Norm Situation Conduct :=
  { craftsmanBan with overrides := fun src => src.act ≠ "Zakon o zaštiti zraka" }

/-- The Zakon o prekršajima with čl. 113 st. 2 not reaching this later law: because the later of two clauses decides
(`docs/method/conflicts.md`, "Two laws that each claim priority"), or because no law binds later ones. -/
def miscNoClause : Norm Situation Conduct := { misc with overrides := fun _ => False }

/-- Without čl. 113 st. 2 nothing points to the Zakon o prekršajima. -/
theorem nothing_for_misc (a : Norm Situation Conduct) (hs : a.source = airSource "čl. 78 st. 2") (he : a.enacted = 20240921)
    (hc : a.scope = craftsmanBan.scope) (hy : ∀ src, ¬ a.yields src) (β : Basis) : ¬ PrevailsBy β miscNoClause a := by
  cases β with
  | specialis =>
    intro h
    have h1 := h.2.2.1 (caseOf .responsiblePerson .other) (by simp [miscNoClause, misc, caseOf])
    rw [hc] at h1
    simp [craftsmanBan, air, caseOf] at h1
  | posterior =>
    intro h
    have h1 := h.2.2.2.2
    rw [he] at h1
    simp [miscNoClause, misc] at h1
  | superior =>
    intro h
    rcases h.1 with ⟨_, h1⟩ | ⟨h1, _⟩ | h1
    · rw [hs] at h1
      exact absurd h1 (by decide)
    · exact absurd h1 (by decide)
    · exact h1
  | express =>
    intro h
    rcases h with h1 | h1
    · exact hy _ h1
    · exact h1.1

/-- **If čl. 1 st. 2 of the air law is a clause of priority**, it is the later one, and the air law prevails: no defect. -/
theorem settled_if_own_clause : Settled craftsmanBanOwnClause miscNoClause :=
  ⟨⟨.express, rfl, Or.inr ⟨by simp [craftsmanBanOwnClause, miscNoClause, misc, miscSource], rfl, rfl⟩⟩,
    nothing_for_misc _ rfl rfl rfl (fun _ h => h)⟩

/-- Čl. 113 st. 2 read as not binding later legislators: the later air law prevails even without a clause of its own. -/
theorem settled_if_clause_not_prospective : Settled craftsmanBan miscNoClause :=
  ⟨⟨.posterior, rfl, rfl, rfl, by simp [miscNoClause, misc, craftsmanBan, air, airSource, miscSource],
      by simp [miscNoClause, misc], by simp [miscNoClause, misc, craftsmanBan, air]⟩,
    nothing_for_misc _ rfl rfl rfl (fun _ h => h)⟩

/-- Both clauses at full strength: they cancel out, and the conflict stays. -/
theorem conflict_if_both_clauses : GenuineConflict craftsmanBanOwnClause misc := by
  refine ⟨witness, collide_always "čl. 78 st. 2" .art78 .craftsman (by decide) witness ⟨rfl, rfl, rfl⟩, ?_, ?_⟩
  · intro h
    exact h.2 .express (Or.inr ⟨by simp [misc, craftsmanBanOwnClause, craftsmanBan, air, airSource], rfl, rfl⟩)
  · intro h
    exact h.2 .express (Or.inr ⟨by simp [misc, craftsmanBanOwnClause, miscSource], rfl, rfl⟩)

/-- The second sentence of čl. 32 st. 3 read as fixing the length for responsible persons only: 'obavlja određene poslove' are
the words of st. 1 and 2 on them, not those of the first sentence. -/
def miscLengthResponsibleOnly : Norm Situation Conduct :=
  { misc with deontic := .duty fun s c => ∀ d, c = some d →
      Conditions s ∧ (s.offender = .responsiblePerson → s.threeMonths ≤ d ∧ d ≤ s.oneYear) }

/-- Then nothing collides for a craftsman who meets the conditions of the first sentence. -/
theorem craftsman_free_if_length_for_responsible_only (s : Situation) (h : Conditions s) :
    ¬ Collide craftsmanBan miscLengthResponsibleOnly s := by
  intro ⟨ha, _, _, _, hn⟩
  refine hn fun d _ => ⟨h, fun hr => ?_⟩
  have h1 : s.offender = .craftsman := ha.1.2.1
  rw [h1] at hr
  cases hr

end BihLaw.Findings.Bih2735CrossCheck
