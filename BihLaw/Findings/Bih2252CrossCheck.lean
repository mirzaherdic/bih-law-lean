import BihLaw.Defeasible

/-!
# BIH-2252, blind cross-check (MH-1968)

Independent second formalization, from the claim and the corpus text only. Čl. 345 st. 3 says the perpetrator's doctor 'neće se kazniti' for
not reporting; st. 4 says that 'kaznit će se i doktor medicine' where the offence was committed against a child. Neither paragraph mentions the
other. Both have stood in the law since 36/03 (58/25 only deleted 'ili maloljetniku' from st. 4).
-/

namespace BihLaw.Findings.Bih2252CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The person who did not report. -/
inductive Profession where
  /-- 'ljekar' (st. 3), 'doktor medicine' (st. 4) -/
  | doctor
  /-- 'doktor stomatologije, babica ili zdravstveni djelatnik, psiholog, javni bilježnik i djelatnik socijalne zaštite' (st. 4) -/
  | otherListed
  /-- 'vjerski ispovjednik' (st. 3) -/
  | confessor
  /-- 'branitelj' (st. 3) -/
  | defender
  | none
  deriving DecidableEq

/-- One person's failure to report one offence or its perpetrator. -/
structure Situation where
  profession : Profession
  /-- the profession is exercised for the perpetrator: 'branitelj, ljekar ili vjerski ispovjednik učinitelja' -/
  servesPerpetrator : Bool
  /-- spouse, partner, relative or adoptive relative of st. 3 -/
  closeToPerpetrator : Bool
  /-- 'zna za učinitelja' or 'zna da je takvo djelo učinjeno' (st. 1) -/
  knows : Bool
  /-- 'službena ili odgovorna osoba' who learnt of it 'u vršenju svoje dužnosti' (st. 2) -/
  learntInOfficialDuty : Bool
  reports : Bool
  /-- 'može se izreći kazna dugotrajnog zatvora' (st. 1) -/
  longTermPrison : Bool
  /-- 'kazna zatvora pet godina … ili teža kazna' (st. 2) -/
  fiveYearsOrMore : Bool
  /-- 'od takve prijave ovisi blagovremeno otkrivanje' (st. 1) -/
  discoveryDepends : Bool
  /-- age of the victim of the unreported offence -/
  victimAge : Nat

/-- St. 1. -/
def BasicOffence (s : Situation) : Prop :=
  s.knows = true ∧ s.longTermPrison = true ∧ s.reports = false ∧ s.discoveryDepends = true

/-- St. 2. -/
def OfficialOffence (s : Situation) : Prop :=
  s.learntInOfficialDuty = true ∧ s.fiveYearsOrMore = true ∧ s.reports = false

/-- 'krivično djelo iz st. 1. i 2. ovog člana': either of them -/
def NotReporting (s : Situation) : Prop := BasicOffence s ∨ OfficialOffence s

/-- 'Dijete je osoba koja nije navršila 18 godina života' (čl. 2 st. 12). -/
def AgainstChild (s : Situation) : Prop := s.victimAge < 18

/-- The court's answer. -/
inductive Outcome where
  | punished
  | notPunished
  deriving DecidableEq

/-- Čl. 345 st. 3: 'Za krivično djelo iz st. 1. i 2. ovog člana neće se kazniti osoba kojoj je učinitelj bračni drug, … ili koja je branitelj,
ljekar ili vjerski ispovjednik učinitelja.' No limit by the victim. -/
def immunity : Norm Situation Outcome where
  source := kz "čl. 345 st. 3"
  scope s := NotReporting s ∧ (s.closeToPerpetrator = true ∨
    (s.servesPerpetrator = true ∧ (s.profession = .defender ∨ s.profession = .doctor ∨ s.profession = .confessor)))
  deontic := .duty fun _ c => c = .notPunished

/-- Čl. 345 st. 4: 'Za krivična djela iz st. 1. i 2. ovog člana kaznit će se i doktor medicine, doktor stomatologije, babica ili zdravstveni
djelatnik, psiholog, javni bilježnik i djelatnik socijalne zaštite, ako je krivično djelo učinjeno prema djetetu.' No limit by whom the doctor
treats. -/
def punishment : Norm Situation Outcome where
  source := kz "čl. 345 st. 4, čl. 345 st. 1"
  scope s := NotReporting s ∧ (s.profession = .doctor ∨ s.profession = .otherListed) ∧ AgainstChild s
  deontic := .duty fun _ c => c = .punished

/-- A doctor learns from a patient that the patient killed a child of eight (čl. 166 st. 2 tač. g, long-term prison), and tells nobody, though
nobody else can lead to the patient. The doctor is in private practice and no official. -/
def witness : Situation :=
  { profession := .doctor, servesPerpetrator := true, closeToPerpetrator := false, knows := true, learntInOfficialDuty := false
    reports := false, longTermPrison := true, fiveYearsOrMore := true, discoveryDepends := true, victimAge := 8 }

/-- Only st. 3: the victim is an adult. -/
def adultVictim : Situation := { witness with victimAge := 40 }

/-- Only st. 4: the doctor treats the child, not the perpetrator. -/
def childsDoctor : Situation := { witness with servesPerpetrator := false }

/-- The conditions cross, also for doctors alone, and one act holds both paragraphs, with no clause on priority. -/
theorem unsettled : ¬ Settled immunity punishment ∧ ¬ Settled punishment immunity :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := adultVictim)
      (by simp [immunity, NotReporting, BasicOffence, adultVictim, witness])
      (by simp [punishment, AgainstChild, adultVictim]))
    (not_moreSpecific_of (t := childsDoctor)
      (by simp [punishment, NotReporting, BasicOffence, AgainstChild, childsDoctor, witness])
      (by simp [immunity, childsDoctor, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The doctor of the perpetrator does not report the killing of a child. By st. 3 the perpetrator's doctor is not punished for the offence of
st. 1; by st. 4 a doctor is punished for it when the victim is a child. The court cannot do both. -/
theorem conflict : GenuineConflict immunity punishment := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, unsettled⟩
  · simp [immunity, NotReporting, BasicOffence, witness]
  · simp [punishment, NotReporting, BasicOffence, AgainstChild, witness]
  · intro c ⟨h1, h2⟩
    have h1 : c = .notPunished := h1
    have h2 : c = .punished := h2
    rw [h1] at h2
    cases h2

/-- St. 3 with st. 4 read as an exception to it. -/
def immunityWithException : Norm Situation Outcome :=
  { immunity with exceptions := [{ source := kz "čl. 345 st. 4", holds := punishment.scope }] }

/-- Control, the other reading: if 'kaznit će se i' lifts the immunity of st. 3, nothing collides. For it: 'ko' in st. 1 already reaches every
doctor, so for that offence st. 4 would add nothing else. Against it: st. 4 has no 'izuzetno' and no word on st. 3 and names dentists,
notaries and others whom st. 3 never protected; and for st. 2, which reaches only an 'službena ili odgovorna osoba', 'i' adds persons. -/
theorem no_conflict_if_exception : ¬ GenuineConflict immunityWithException punishment := by
  intro ⟨s, hc, _⟩
  exact hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1.1

end BihLaw.Findings.Bih2252CrossCheck
