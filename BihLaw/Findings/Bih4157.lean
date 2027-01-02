import BihLaw.Findings.Bih4154

/-!
# BIH-4157: a public event in a protected nature park is banned unless it promotes nature protection or marks a historic date (USK Zakon o javnim priredbama čl. 6 st. 2 tač. e, čl. 9 st. 1 tač. c) vs freedom of expression without distinction by opinion (European Convention čl. 10 with čl. 14, Covenant čl. 19)

Formalized in MH-3664. Twins on the freedom of assembly: BIH-3381, 3382, 3383. Sources of the treaties: `BihLaw/Findings/Bih4154.lean`.

**The cantonal law** (Službeni glasnik Unsko-sanskog kantona 4/24):
* čl. 6 st. 2: 'Održavanje javne priredbe ne može se održati na sljedećim mjestima: … e) u nacionalnim parkovima i zaštićenim parkovima prirode osim javnih priredbi koje imaju za cilj unapređenje i popularizaciju zaštite prirode i čovjekove okoline, kao i
  obilježavanja značajnih historijskih datuma i uz saglasnost upravitelja'. Tač. a to d and f ban a place only if something is hindered or endangered; tač. e asks for no harm.
* čl. 9 st. 1 tač. c: the police administration 'će rješenjem zabraniti' an event 'prijavljena na prostoru na kojem se u skladu sa ovim Zakonom ne može održavati'.
* čl. 5 st. 1: the event is held for income in a registered activity and needs extra security.

**'I uz saglasnost upravitelja'** is read as a further condition of the two favoured aims ('i'), not as a way in for any other event. If the consent alone were enough, nothing would collide where it is given (`no_collision_if_consent_is_enough`).

**The treaties.** Čl. 10 as in BIH-4154; čl. 14: the rights are secured 'bez diskriminacije po bilo kojoj osnovi, kao što su … političko ili drugo mišljenje, … ili drugi status'. A limit that discriminates is no permitted limit even if it serves an aim of čl. 10 st. 2,
so the freedom gives way only to a ban that is necessary and does not discriminate.
Covenant čl. 19 st. 3: 'potrebna su iz razloga' of listed aims. Nature protection is on neither list; it would have to be drawn from public order, health or the rights of others, which is part of the open term.

**The open terms.** Whether the ban is necessary, and whether letting in only some aims is discrimination, is for the courts; the theorem supposes that one of the two fails. Against the hypothesis: people do harm sensitive nature, the law may want few of them
there, and an event that needs extra security is a large one. For it: the harm to nature does not turn on the aim (`aim_decides`), and Ulusoy and Others v. Turkey (34797/03), §§ 44, 53, asks for the closest scrutiny of prior restraints on a play.
No judgment on events in nature parks was found.

**The place.** The event could be held outside the park. The freedom is read as including the choice of the place; if not, nothing collides (`no_collision_if_place_not_protected`).

**Left out of the situation type**: as in BIH-4154.
-/

namespace BihLaw.Findings.Bih4157

open BihLaw

inductive Place where
  | nationalPark
  | naturePark
  | elsewhere
  deriving Repr, DecidableEq

/-- What the event is for ('cilj'). -/
inductive Aim where
  /-- the promotion of the protection of nature and the environment -/
  | natureProtection
  /-- the marking of an important historic date -/
  | historicDate
  | other
  deriving Repr, DecidableEq

/-- A gathering for income, reported in time and in due form. -/
structure Event where
  /-- 'radi ostvarivanja prihoda u okviru registrovane djelatnosti' -/
  forIncome : Bool
  /-- it needs extra security -/
  needsMeasures : Bool
  place : Place
  aim : Aim
  /-- the manager of the park agrees -/
  consent : Bool
  /-- it imparts information or ideas -/
  expressive : Bool
  deriving Repr

/-- Whether the police forbid the event. -/
abbrev Banned := Bool

/-- `Holds`: forbidding this event at this place is necessary in a democratic society for an aim of čl. 10 st. 2. -/
def necessary : OpenTerm Event :=
  { term := "neophodne u demokratskom društvu", source := Bih4154.conventionSource "čl. 10 st. 2"
    decidedBy := Bih4154.necessary.decidedBy, why := Bih4154.necessary.why }

/-- The test of the Covenant. -/
def necessaryCovenant : OpenTerm Event :=
  { term := "potrebna su iz razloga", source := Bih4154.covenantSource "čl. 19 st. 3"
    decidedBy := Bih4154.necessaryCovenant.decidedBy, why := Bih4154.necessaryCovenant.why }

/-- `Holds`: to forbid this event while one that differs only in its aim is let is discrimination: the aim is an opinion or another status, and the difference has no sufficient reason. -/
def discrimination : OpenTerm Event :=
  { term := "bez diskriminacije", source := Bih4154.conventionSource "čl. 14"
    decidedBy := "the courts, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

def InPark (s : Event) : Prop := s.place = .nationalPark ∨ s.place = .naturePark

/-- One of the two aims tač. e lets in. -/
def Favoured (s : Event) : Prop := s.aim = .natureProtection ∨ s.aim = .historicDate

/-- Čl. 9 st. 1 tač. c with čl. 6 st. 2 tač. e and čl. 5 st. 1 (quoted above). Conditions: an event (for income, needing extra security); in a national park or a protected nature park; not one that has a favoured aim and the manager's consent.
Compliant: the police forbid it. -/
def ban : Norm Event Banned :=
  { source := Bih4154.uskSource "čl. 6 st. 2 tač. e, čl. 9 st. 1 tač. c"
    scope := fun s => s.forIncome = true ∧ s.needsMeasures = true ∧ InPark s ∧ ¬ (Favoured s ∧ s.consent = true)
    deontic := .duty fun _ c => c = true }

/-- Convention čl. 10 with čl. 14 and Ustav BiH čl. II st. 6 (above). Condition: the event is an expression. Exception: forbidding it is necessary (čl. 10 st. 2) and does not discriminate (čl. 14). Compliant: the police do not forbid it.
Priority over all other law: Ustav BiH čl. II st. 2. -/
def freedom : Norm Event Banned :=
  { source := Bih4154.conventionSource "čl. 10, čl. 14"
    scope := fun s => s.expressive = true
    exceptions := [{ source := Bih4154.conventionSource "čl. 10 st. 2, čl. 14", holds := fun s => necessary.Holds s ∧ ¬ discrimination.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Covenant čl. 19 (quoted above), on its own test alone. No priority clause is claimed for it. -/
def freedomCovenant : Norm Event Banned :=
  { source := Bih4154.covenantSource "čl. 19"
    scope := fun s => s.expressive = true
    exceptions := [{ source := Bih4154.covenantSource "čl. 19 st. 3", holds := fun s => necessaryCovenant.Holds s }]
    deontic := .duty fun _ c => c = false }

/-- A play with sold tickets on the car park of a village inside a national park; the park's manager agrees. -/
def witness : Event :=
  { forIncome := true, needsMeasures := true, place := .nationalPark, aim := .other, consent := true, expressive := true }

theorem ban_applies : ban.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, fun h => h.1.elim (fun h' => Aim.noConfusion h') (fun h' => Aim.noConfusion h')⟩

/-- The witness in words: a theatre company reports, in time and in full, a play with sold tickets on the car park of a village inside a national park; the park's manager agrees. Čl. 6 st. 2 tač. e with čl. 9 st. 1 tač. c has the police forbid it, because it neither
promotes nature protection nor marks a historic date. If that ban is not necessary in a democratic society in this case, or if it discriminates by the aim of the event, čl. 10 with čl. 14 of the Convention forbids it. Two legal orders, and neither norm yields. -/
theorem conflict (h : ¬ necessary.Holds witness ∨ discrimination.Holds witness) : GenuineConflict ban freedom :=
  ⟨witness, ⟨ban_applies,
      ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact fun ⟨hn, hd⟩ => h.elim (fun h' => h' hn) hd⟩,
      fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- On necessity alone. -/
theorem conflict_necessity (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom := conflict (Or.inl h)

/-- On discrimination alone, whatever the court holds on necessity. -/
theorem conflict_discrimination (h : discrimination.Holds witness) : GenuineConflict ban freedom := conflict (Or.inr h)

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict ban freedomCovenant :=
  ⟨witness, ⟨ban_applies, ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩,
      fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The Convention is the norm to apply; that does not cure the ban. -/
theorem convention_superior : PrevailsBy .superior freedom ban :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- Only the aim counts: the same event at the same place, with the same consent, is not banned under this rule if it promotes nature protection. -/
theorem aim_decides : ban.applies witness ∧ ¬ ban.applies { witness with aim := .natureProtection } :=
  ⟨ban_applies, fun h => h.1.2.2.2 ⟨Or.inl rfl, rfl⟩⟩

/-- If the ban is necessary and does not discriminate, nothing collides. -/
theorem no_collision_if_justified (s : Event) (hn : necessary.Holds s) (hd : ¬ discrimination.Holds s) : ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, hn, hd⟩

theorem no_collision_covenant_if_necessary (s : Event) (h : necessaryCovenant.Holds s) : ¬ Collide ban freedomCovenant s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The rule bans nothing outside the parks. -/
theorem elsewhere_may (s : Event) (h : s.place = .elsewhere) : ¬ ban.applies s := by
  intro ha
  rcases ha.1.2.2.1 with hp | hp
  · exact Place.noConfusion (h.symm.trans hp)
  · exact Place.noConfusion (h.symm.trans hp)

/-- The reading not taken: the manager's consent lets in an event with any aim. -/
def banConsentEnough : Norm Event Banned :=
  { ban with scope := fun s => s.forIncome = true ∧ s.needsMeasures = true ∧ InPark s ∧ ¬ (Favoured s ∨ s.consent = true) }

theorem no_collision_if_consent_is_enough (s : Event) (h : s.consent = true) : ¬ Collide banConsentEnough freedom s :=
  fun hc => hc.1.1.2.2.2 (Or.inr h)

/-- The reading not taken: the freedom gives no say in the place, so a ban that leaves every other place open does not touch it. -/
def placeNotProtected : Norm Event Banned := { freedom with deontic := .duty fun _ _ => True }

theorem no_collision_if_place_not_protected (s : Event) : ¬ Collide ban placeNotProtected s :=
  fun hc => hc.2.2 true ⟨rfl, trivial⟩

end BihLaw.Findings.Bih4157
