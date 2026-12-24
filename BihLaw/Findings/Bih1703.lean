import BihLaw.Defeasible

/-!
# BIH-1703 (rejected): change of a minor's name: decided alone by the parent the child lives with (Porodični zakon FBiH čl. 142 st. 1) vs with the other parent's consent or a decision of the guardianship authority (Zakon o ličnom imenu čl. 13 st. 2–4)

Examined in MH-1255. The texts.
* Porodični zakon (35/05, 31/14, 32/19) čl. 142 st. 1: 'Ako roditelji ne žive u porodičnoj zajednici, roditeljsko staranje ostvaruje
  roditelj sa kojim dijete živi. U slučaju kada je drugi roditelj spriječen da se stara o djetetu, ili je nepoznatog boravišta, ili ne
  izvršava obavezu izdržavanja, ili je nedostupan, roditelj sa kojim dijete živi samostalno odlučuje o zaštiti osobnih, imovinskih i
  drugih interesa djeteta i nije potrebna saglasnost drugog roditelja.' In force 28 June 2005 (čl. 388; published 20 June), applied
  from six months later; neither 31/14 nor 32/19 touched it.
* Zakon o ličnom imenu (7/12) čl. 13 st. 2: 'Lično ime maloljetnog djeteta čiji roditelji ne žive u braku promijenit će se na zahtjev
  jednog od roditelja, uz saglasnost drugog roditelja.' St. 3: 'U slučaju da drugi roditelj nije dao saglasnost … odluku o sporu
  donijet će nadležni organ starateljstva.' St. 4: 'Saglasnost iz stava 2. ovoga člana nije potrebna kada prebivalište drugog
  roditelja nije poznato ili kada mu je oduzeta poslovna sposobnost ili roditeljsko staranje.' In force 2 February 2012 (čl. 25;
  published 25 January).

**Why rejected.** The two laws have one legal order and one rank, and neither names the other on this point (names law čl. 7 cites the
Family Law only for adoption).
* *If 'osobnih … interesa djeteta' reaches a change of name*, the provisions collide (`collide_change`), but the names law is the
  later one and no rule points back to the Family Law: čl. 142 st. 1 is not the narrower rule, since it covers every personal, property
  and other interest of the child. *Lex posterior* settles the pair (`settled_change`). The subject speaks for the same result: the
  names law regulates 'određivanje i promjena ličnog imena' (čl. 1), and its čl. 13 st. 4 answers the very question of čl. 142 st. 1,
  when the other parent's consent is not needed. Its list takes over the unknown residence and leaves out unpaid maintenance.
* *If it does not reach it*, nothing collides (`no_collision_if_names_outside`). The Family Law has its own rule on the child's name,
  čl. 133: the parents agree, else the guardianship authority decides, as in the names law. Against this reading: čl. 129 st. 1
  defines all parental care by the 'zaštitu osobnih i imovinskih prava i interesa', and čl. 133 stands among its provisions. The text
  leaves the question open; the result does not depend on it.

**The objection weighed**: the Family Law is narrower on the person, a parent who lives apart and defaults. Cut down to names it is still
not strictly narrower: it reaches married parents who live apart, and names law čl. 13 st. 2 does not (`settled_change_names_only`).
Only when it is also cut down to unmarried parents do the rules point opposite ways (`unsettled_if_cut_down`). These cuts are not in the
article, and `docs/method/formalizing.md` ('Priority data') bars a restriction that makes a norm look special.

**The first name given at birth** (names law čl. 6 st. 1, 4, 5) has the same answer: `settled_first`.

Modelling choices. 'Spriječen' and 'nedostupan' need an assessment in the single case; they are plain fields here because no theorem
rests on them (the witnesses use unpaid maintenance only). Dead and unknown parents are fields of names law čl. 6 st. 5; čl. 13 st. 4 does not
name them. The consent of a child over ten (čl. 13 st. 5) concerns another person and is left out. Correction 41/05 of the Family Law was
not read: its text was not found.
-/

namespace BihLaw.Findings.Bih1703

open BihLaw

/-- What is to be decided for the child. -/
inductive Matter where
  /-- the change of a minor's name (names law čl. 13) -/
  | nameChange
  /-- the first name and surname, given at birth (names law čl. 6) -/
  | firstName
  /-- any other personal, property or other interest, such as schooling -/
  | other
  deriving DecidableEq, Repr

/-- A decision for a minor child, asked for by the parent the child lives with. -/
structure Case where
  matter : Matter
  /-- 'roditelji ne žive u braku' -/
  notMarried : Bool
  /-- 'roditelji ne žive u porodičnoj zajednici' -/
  liveApart : Bool
  /-- 'ne izvršava obavezu izdržavanja' -/
  noMaintenance : Bool := false
  /-- 'spriječen' to care for the child, to exercise parental care -/
  prevented : Bool := false
  /-- 'nedostupan' -/
  unavailable : Bool := false
  /-- 'nepoznatog boravišta', 'prebivalište … nije poznato' -/
  residenceUnknown : Bool := false
  /-- 'oduzeta poslovna sposobnost' -/
  noCapacity : Bool := false
  /-- 'oduzeto roditeljsko staranje' -/
  noCare : Bool := false
  /-- 'nije živ' or 'nepoznat' -/
  deadOrUnknown : Bool := false
  deriving DecidableEq, Repr

/-- On what the decision rests besides the will of the parent the child lives with. -/
structure Decision where
  /-- the other parent consents; for the first name the parents agree, also where čl. 6 st. 2 presumes it -/
  otherConsents : Bool
  /-- the guardianship authority has decided -/
  authorityDecided : Bool
  deriving DecidableEq, Repr

def familySrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05, 31/14, 32/19", article := "čl. 142 st. 1" }

def namesSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ličnom imenu",
    gazette := "Službene novine Federacije BiH 7/12", article := article }

/-- The conditions of the second sentence of čl. 142 st. 1: the parents live apart and the other parent is prevented, of unknown
residence, does not pay maintenance or is unavailable. -/
def Defaults (s : Case) : Prop :=
  s.liveApart = true ∧
    (s.prevented = true ∨ s.residenceUnknown = true ∨ s.noMaintenance = true ∨ s.unavailable = true)

/-- Family Law čl. 142 st. 1 (quoted above), on the reading that reaches names. The article sets no condition on the matter: 'osobnih,
imovinskih i drugih interesa'. Allowed: to decide alone, with or without the other's consent or an authority. -/
def decidesAlone : Norm Case Decision :=
  { source := familySrc, enacted := 20050628,
    scope := Defaults,
    deontic := .permission fun _ _ => True }

/-- Names law čl. 13 st. 2 and 3 (quoted above). Conditions: a change of a minor's name, parents not married to each other.
Compliant: the other parent consents, or the guardianship authority has decided. St. 4 is the exception. -/
def changeNeedsConsent : Norm Case Decision :=
  { source := namesSrc "čl. 13 st. 2, 3", enacted := 20120202,
    scope := fun s => s.matter = .nameChange ∧ s.notMarried = true,
    exceptions := [{ source := namesSrc "čl. 13 st. 4",
                     holds := fun s => s.residenceUnknown = true ∨ s.noCapacity = true ∨ s.noCare = true }],
    deontic := .duty fun _ d => d.otherConsents = true ∨ d.authorityDecided = true }

/-- Names law čl. 6 st. 1 and 4: 'Lično ime djeteta sporazumno određuju roditelji'; 'Ako se roditelji nisu sporazumjeli … lično ime
određuje nadležni centar za socijalni rad kao organ starateljstva'. Exception, st. 5: 'Ako jedan roditelj nije živ ili je spriječen vršiti
roditeljsko staranje ili je nepoznat ili je nepoznatog boravišta, lično ime djetetu određuje samostalno drugi roditelj.' -/
def firstNameByAgreement : Norm Case Decision :=
  { source := namesSrc "čl. 6 st. 1, 4", enacted := 20120202,
    scope := fun s => s.matter = .firstName,
    exceptions := [{ source := namesSrc "čl. 6 st. 5",
                     holds := fun s => s.deadOrUnknown = true ∨ s.prevented = true ∨ s.residenceUnknown = true }],
    deontic := .duty fun _ d => d.otherConsents = true ∨ d.authorityDecided = true }

/-- Divorced parents; the other parent's address is known, but that parent pays no maintenance. -/
def unpaid (m : Matter) : Case := { matter := m, notMarried := true, liveApart := true, noMaintenance := true }

/-- The contents collide if čl. 142 st. 1 reaches names: what removes the defect is the priority. -/
theorem collide_change : Collide decidesAlone changeNeedsConsent (unpaid .nameChange) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inl rfl))⟩, ⟨⟨rfl, rfl⟩, ?_⟩,
    ⟨false, false⟩, trivial, ?_⟩
  · intro e he
    cases List.mem_singleton.mp he
    simp [unpaid]
  · simp

theorem collide_first : Collide decidesAlone firstNameByAgreement (unpaid .firstName) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr (Or.inl rfl))⟩, ⟨rfl, ?_⟩,
    ⟨false, false⟩, trivial, ?_⟩
  · intro e he
    cases List.mem_singleton.mp he
    simp [unpaid]
  · simp

/-- A later norm of the names law is settled over a norm of the Family Law that is not strictly narrower. -/
theorem settled_of_not_narrower {later earlier : Norm Case Decision} {article : String}
    (hl : later.source = namesSrc article) (he : earlier.source = familySrc)
    (hdl : later.enacted = 20120202) (hde : earlier.enacted = 20050628)
    (hn : ¬ MoreSpecific earlier later)
    (hy : ∀ src, ¬ later.yields src) (ho : ∀ src, ¬ earlier.overrides src) (hr : ∀ src, ¬ earlier.outranks src) :
    Settled later earlier := by
  refine ⟨⟨.posterior, rfl, ?_⟩, ?_⟩
  · refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · show later.source.jurisdiction = earlier.source.jurisdiction
      rw [hl, he]; rfl
    · show later.source.rank = earlier.source.rank
      rw [hl, he]; rfl
    · rw [hl, he]; show "Zakon o ličnom imenu" ≠ "Porodični zakon Federacije Bosne i Hercegovine"; decide
    · rw [hde]; decide
    · rw [hde, hdl]; decide
  intro β hp
  cases β with
  | specialis => exact hn hp.2.2
  | posterior =>
    have h := hp.2.2.2.2
    rw [hde, hdl] at h
    exact absurd h (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · have h := h.2
      rw [hl, he] at h
      exact absurd h (by simp [familySrc, namesSrc, Rank.Above])
    · have h := h.1
      rw [he] at h
      exact Jurisdiction.noConfusion h
    · exact hr _ h
  | express => exact hp.elim (hy _) (fun h => ho _ h.1)

/-- Čl. 13 of the names law prevails over čl. 142 st. 1 as the later rule. Čl. 142 st. 1 is not narrower: it also covers, say,
schooling. -/
theorem settled_change : Settled changeNeedsConsent decidesAlone :=
  settled_of_not_narrower rfl rfl rfl rfl
    (not_moreSpecific_of (t := unpaid .other) ⟨rfl, Or.inr (Or.inr (Or.inl rfl))⟩ (fun h => Matter.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same for the first name (names law čl. 6). -/
theorem settled_first : Settled firstNameByAgreement decidesAlone :=
  settled_of_not_narrower rfl rfl rfl rfl
    (not_moreSpecific_of (t := unpaid .other) ⟨rfl, Or.inr (Or.inr (Or.inl rfl))⟩ (fun h => Matter.noConfusion h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **The rejection**, for the change of a name and for the first name. -/
theorem not_genuine : ¬ GenuineConflict decidesAlone changeNeedsConsent ∧
    ¬ GenuineConflict decidesAlone firstNameByAgreement :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_change) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_first) h⟩

/-- Čl. 142 st. 1 on the second reading: names are outside it and left to čl. 133. -/
def decidesAloneNotNames : Norm Case Decision :=
  { decidesAlone with scope := fun s => s.matter = .other ∧ Defaults s }

/-- On that reading nothing collides. -/
theorem no_collision_if_names_outside (s : Case) :
    ¬ Collide decidesAloneNotNames changeNeedsConsent s ∧ ¬ Collide decidesAloneNotNames firstNameByAgreement s := by
  constructor
  · intro h
    have h1 : s.matter = .other := h.1.1.1
    have h2 : s.matter = .nameChange := h.2.1.1.1
    rw [h1] at h2; exact Matter.noConfusion h2
  · intro h
    have h1 : s.matter = .other := h.1.1.1
    have h2 : s.matter = .firstName := h.2.1.1
    rw [h1] at h2; exact Matter.noConfusion h2

/-- Čl. 142 st. 1 cut down to changes of name. -/
def decidesAloneOnChange : Norm Case Decision :=
  { decidesAlone with scope := fun s => s.matter = .nameChange ∧ Defaults s }

/-- Even so it is not strictly narrower than čl. 13 st. 2: it reaches married parents who live apart. -/
theorem settled_change_names_only : Settled changeNeedsConsent decidesAloneOnChange :=
  settled_of_not_narrower rfl rfl rfl rfl
    (not_moreSpecific_of (t := { unpaid .nameChange with notMarried := false })
      ⟨rfl, rfl, Or.inr (Or.inr (Or.inl rfl))⟩ (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 142 st. 1 cut down to changes of name and to unmarried parents, the reading **not** taken. -/
def decidesAloneCutDown : Norm Case Decision :=
  { decidesAlone with scope := fun s => (s.matter = .nameChange ∧ s.notMarried = true) ∧ Defaults s }

/-- The limit of the rejection: with both cuts the earlier rule is the special one, and nothing settles the pair. -/
theorem unsettled_if_cut_down :
    ¬ Settled decidesAloneCutDown changeNeedsConsent ∧ ¬ Settled changeNeedsConsent decidesAloneCutDown :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.1, { matter := .nameChange, notMarried := true, liveApart := false }, ⟨rfl, rfl⟩,
      fun h => Bool.noConfusion h.2.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih1703
