import BihLaw.Defeasible

/-!
# BIH-2685, cross-check (MH-2340)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

A civil servant in Županija Zapadnohercegovačka is prosecuted for an offence committed in office that is punishable by at most five
years of prison. The cantonal law orders the head of the body to suspend them at once because the proceedings were opened. The
criminal procedure law of the Federation lets the consequences of opening proceedings begin, for such offences, only on the day of
the convicting judgment.

The situation, the conduct and the norm of the criminal procedure law are also used by the cross-checks of BIH-2686 and BIH-2688.
-/

namespace BihLaw.Findings.Bih2685CrossCheck

/-- The main punishments the law lays down for an offence. `prisonMax` is the greatest prison sentence in months (0: no prison);
`fine` says that a fine is laid down as a main punishment. -/
structure Penalty where
  prisonMax : Nat
  fine : Bool
  deriving DecidableEq

/-- ZKP čl. 19, second sentence: 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom
kaznom'. Five years exactly are within 'do pet godina'; where prison and a fine are alternatives, the prison sentence decides. -/
def Penalty.light (p : Penalty) : Prop :=
  (0 < p.prisonMax ∧ p.prisonMax ≤ 60) ∨ (p.prisonMax = 0 ∧ p.fine = true)

instance (p : Penalty) : Decidable p.light := by unfold Penalty.light; infer_instance

/-- A person and the criminal case against them. Days are counted from any fixed day. -/
structure Case where
  /-- Appointed by a decision to a civil servant's post in a body of the civil service that the cantonal law covers. -/
  civilServant : Bool
  /-- A special law regulates the status of this body's servants otherwise. -/
  specialStatute : Bool
  /-- The day the criminal proceedings were opened ('pokrenut'). No article cited says which act opens them (the order for an
  investigation, the indictment or its confirmation), so the theorems hold for every choice. -/
  openedOn : Option Nat
  /-- The proceedings are conducted under the criminal procedure law of the Federation (its čl. 1), not before the Court of BiH. -/
  underFederalProcedure : Bool
  /-- The offence was committed in the performance of official duty. -/
  inOffice : Bool
  penalty : Penalty
  /-- The case rests on the facts considered in disciplinary proceedings against the servant. -/
  sameFactsAsDisciplinary : Bool
  /-- The day the indictment was confirmed. -/
  confirmedOn : Option Nat
  /-- The day the convicting judgment was given, final or not. -/
  convictedOn : Option Nat
  /-- The criminal court itself forbade the person to perform official duties (ZKP čl. 140a st. 1 tač. a). -/
  courtBan : Bool
  deriving DecidableEq

/-- What the head of the body does: the day from which the servant is suspended **because criminal proceedings were opened**, or
`none`. A suspension on another ground is not described here: detention (tač. b of the cantonal articles) or disciplinary
proceedings. -/
abbrev Conduct := Option Nat

/-- ZKP čl. 19: the day from which the consequences of opening the proceedings may take effect. -/
def effectDay (s : Case) : Option Nat :=
  if s.penalty.light then s.convictedOn else s.confirmedOn

/-- The suspension takes effect on the day the proceedings are opened or at most `n` days later. 'Odmah' has no number of days in the
law; `n` leaves it open, and the conflict is proved for every `n`. -/
def suspendedAtOnce (n : Nat) (s : Case) (c : Conduct) : Prop :=
  ∃ o d, s.openedOn = some o ∧ c = some d ∧ o ≤ d ∧ d ≤ o + n

def actZKP : String := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"

def sourceZKP (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := actZKP
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article }

/-- ZKP čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove posljedice, ako
ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora
do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira
na to je li postala pravomoćna."

The rule is a duty not to let the consequence take effect before its day. Suspension from work is read as a 'ograničenje određenih
prava': the servant may not do the work of the post, to which čl. 64 st. 2 of the cantonal law returns them after an acquittal.
'Ako ovim zakonom nije drugačije određeno' looks at this law only: its čl. 140a st. 1 tač. a lets the court forbid official duties
earlier, which is the exception. -/
def zkp19 : Norm Case Conduct where
  source := sourceZKP "čl. 19"
  enacted := 20030801
  scope s := s.civilServant = true ∧ s.underFederalProcedure = true ∧ s.openedOn.isSome = true
  exceptions := [{ source := sourceZKP "čl. 140a st. 1 tač. a", holds := fun s => s.courtBan = true }]
  deontic := .duty fun s c => ∀ d, c = some d → ∃ e, effectDay s = some e ∧ e ≤ d

/-- Zakon o državnim službenicima (ŽZH) čl. 65 st. 1 tač. a: "Ako se pokrene kazneni postupak sukladno članku 64. ovog Zakona,
rukovoditelj tijela državne službe, dužan je državnog službenika odmah suspendirati u slučaju: a) ako je protiv njega pokrenut
kazneni postupak za kazneno djelo počinjeno u vršenju službene dužnosti, i/ili …"

'Sukladno članku 64': its st. 1 speaks of proceedings "na temelju istih činjenica koje se razmatraju u stegovnom postupku", so that is
a condition here. The servant is one of čl. 1 st. 1 and 2; čl. 83 extends the law to other bodies "ako posebnim zakonom … nije
drugačije određeno". No article of the law gives way to the criminal procedure law. St. 2 (offences of five years or more) gives
only a power and does not narrow st. 1. -/
def zzh65 (n : Nat) : Norm Case Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
      article := "čl. 65 st. 1 tač. a" }
  enacted := 20081118
  scope s := s.civilServant = true ∧ s.specialStatute = false ∧ s.openedOn.isSome = true ∧ s.inOffice = true ∧
    s.sameFactsAsDisciplinary = true
  deontic := .duty (suspendedAtOnce n)

/-- A suspension at once cannot respect čl. 19 where, for an offence of at most five years, no convicting judgment was given within
the days that 'odmah' leaves. -/
theorem clash {n : Nat} {s : Case} {o : Nat} (ho : s.openedOn = some o) (hl : s.penalty.light)
    (hc : ∀ e, s.convictedOn = some e → o + n < e) (c : Conduct) :
    ¬ (suspendedAtOnce n s c ∧ ∀ d, c = some d → ∃ e, effectDay s = some e ∧ e ≤ d) := by
  rintro ⟨⟨o', d, ho', hd, _, hle⟩, h⟩
  obtain ⟨e, he, hed⟩ := h d hd
  rw [effectDay, if_pos hl] at he
  have hoo : o = o' := Option.some.inj (ho.symm.trans ho')
  have := hc e he
  omega

/-- A servant discloses an official secret by negligence (KZ FBiH čl. 388 st. 4: a fine or prison up to three years), on the facts
of pending disciplinary proceedings. The indictment is confirmed, so the proceedings are open on every reading; there is no judgment
yet, no court ban on official duties. -/
def witness : Case :=
  { civilServant := true, specialStatute := false, openedOn := some 0, underFederalProcedure := true, inOffice := true
    penalty := { prisonMax := 36, fine := true }, sameFactsAsDisciplinary := true, confirmedOn := some 0, convictedOn := none
    courtBan := false }

theorem zkp19_applies {s : Case} (h1 : s.civilServant = true) (h2 : s.underFederalProcedure = true)
    (h3 : s.openedOn.isSome = true) (h4 : s.courtBan = false) : zkp19.applies s := by
  refine ⟨⟨h1, h2, h3⟩, ?_⟩
  intro e he
  simp only [zkp19, List.mem_singleton] at he
  subst he
  simp [h4]

/-- **The conflict**, for every length of 'odmah'. In `witness` the head must suspend the servant now, because the proceedings
were opened for an offence in office (čl. 65 st. 1 tač. a); that consequence may begin only with a convicting judgment (ZKP čl. 19,
second sentence), and there is none. The norms belong to two legal orders and neither gives way in its words, so nothing settles them. -/
theorem conflict (n : Nat) : GenuineConflict (zzh65 n) zkp19 := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, by intro e he; cases he⟩, zkp19_applies rfl rfl rfl rfl, ?_⟩, ?_⟩
  · exact clash (o := 0) rfl (by decide) (by intro e he; cases he)
  · exact unsettled_of_order_ne (by simp [zzh65, zkp19, sourceZKP]) (by simp [zzh65]) (by simp [zkp19])

/-! ## Controls -/

/-- For a graver offence nothing need collide: where the proceedings count as opened with the confirmation of the indictment, a suspension
on that day meets both. So the finding is limited to offences of at most five years. -/
theorem no_clash_for_graver_offence (n : Nat) {s : Case} {o : Nat} (ho : s.openedOn = some o)
    (hc : s.confirmedOn = some o) (hg : ¬ s.penalty.light) :
    ∃ c : Conduct, suspendedAtOnce n s c ∧ ∀ d, c = some d → ∃ e, effectDay s = some e ∧ e ≤ d := by
  refine ⟨some o, ⟨o, o, ho, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩, ?_⟩
  intro d hd
  cases hd
  exact ⟨o, by rw [effectDay, if_neg hg, hc], Nat.le_refl _⟩

/-- The reading not taken: čl. 19 fixes the day for every rule that ties a consequence to the opening of proceedings, so that 'odmah'
would run from that day. Then a suspension on that day meets both. The cantonal words tie 'odmah' to the opening ('ako se pokrene kazneni
postupak … odmah') and do not refer to čl. 19. -/
theorem no_clash_if_at_once_runs_from_effect_day {s : Case} {e : Nat} (he : effectDay s = some e) (n : Nat) :
    ∃ c : Conduct, (∃ d, c = some d ∧ e ≤ d ∧ d ≤ e + n) ∧ ∀ d, c = some d → ∃ e, effectDay s = some e ∧ e ≤ d := by
  refine ⟨some e, ⟨e, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩, ?_⟩
  intro d hd
  cases hd
  exact ⟨e, he, Nat.le_refl _⟩

end BihLaw.Findings.Bih2685CrossCheck
