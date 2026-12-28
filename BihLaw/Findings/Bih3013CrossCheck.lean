import BihLaw.Defeasible

/-!
# BIH-3013, cross-check (MH-2743): who lays down the procedure of an investigation into the police

Written from the articles, before the first module was opened.

Zakon o unutrašnjim poslovima Kantona Sarajevo (1/16, with 26/19, 31/19, 39/20, 18/26):

* čl. 60 st. 1: 'Skupštinski nadzor nad zakonitošću rada Ministarstva i Uprave policije vrši radno tijelo Skupštine Kantona nadležno za sigurnost.' St. 2: it
  does so by considering reports, by talks and by looking into files.
* čl. 61 st. 1: 'Radno tijelo iz člana 60. stav (1) ovog Zakona, nakon preuzetih aktivnosti, može odlučiti da o određenim pitanjima bude provedena istraga i
  obavljeno saslušanje svjedoka …'. St. 2: an ad hoc body carries it out.
* čl. 63: 'Radno tijelo iz člana 60. stav (1) ovog zakona, uz saglasnost Zakonodavno-pravne komisije Skupštine Kantona, propisat će sadržaj i način vršenja
  nadzora iz čl. 60. i 61. ovog Zakona.'

Ustav Kantona Sarajevo (1/96 to 31/17):

* čl. 22 st. 1: 'Skupština ili njeni odbori mogu provoditi istrage radi raspravljanja određenih pitanja koja su se pojavila u odnosima unutar Kantona, a u
  kojima je učestvovao bilo koji od poslanika, članova Vlade odnosn organa ili službi kantonalne Vlade, te u tom cilju pozivati svjedoke ili prikupljati druge
  dokaze.'
* čl. 22 st. 2: 'Postupak provođenja istrage u smislu prethodnog stava uređuje Skupština posebnim propisom.'

**Readings.**

* The working body is one of the Assembly's 'odbori', and the investigation it decides on is one of čl. 22 st. 1 though an ad hoc body carries it out for it
  (čl. 61 st. 2, 62 st. 1): the same means (witnesses, other evidence), the same aim. An inference; `no_conflict_if_not_committee` is the other reading.
* 'Skupština' in st. 2 is the Assembly itself: st. 1 has just told it apart from 'njeni odbori'. It passes its regulations by the majority of all deputies
  (čl. 21 st. 2). The consent of another committee does not make the rules the Assembly's.
* 'Način vršenja' of an investigation (čl. 63) is the 'postupak provođenja' of čl. 22 st. 2.
* The Assembly passed the law too. But čl. 63 leaves the whole manner to the working body, and čl. 60 to 62 do not say how witnesses are called and heard. If
  it were enough that the Assembly regulates the outline, or names who regulates, nothing collides: `no_conflict_if_outline_suffices`.

**Priority.** The Constitution ranks above the law, neither gives way by a clause. *Lex superior* names the Constitution as the norm to apply and does not cure
the law.
-/

namespace BihLaw.Findings.Bih3013CrossCheck

/-- Who decides that the matter is looked into. -/
inductive Organ where
  | assembly
  /-- The Assembly's working body for security (čl. 60 st. 1). -/
  | securityBody
  /-- Another committee of the Assembly. -/
  | otherCommittee
  deriving DecidableEq

/-- The two forms of the Assembly's oversight. -/
inductive Form where
  /-- Reports, talks, files (čl. 60 st. 2). -/
  | review
  /-- An investigation with witnesses and other evidence (čl. 61 st. 1; Ustav čl. 22 st. 1). -/
  | investigation
  deriving DecidableEq

structure Case where
  organ : Organ
  form : Form
  /-- It is about the lawfulness of the work of the Ministry or the Police Administration (čl. 60 st. 1). -/
  policeWork : Bool
  /-- It is about certain questions that arose in relations within the Canton (Ustav čl. 22 st. 1). -/
  withinCanton : Bool
  /-- A deputy, a member of the Government, or a body or service of the cantonal Government took part (Ustav čl. 22 st. 1). -/
  officialTookPart : Bool

/-- Who may write rules. -/
inductive Author where
  | assembly
  /-- The working body for security with the consent of the Zakonodavno-pravna komisija. -/
  | bodyWithConsent
  | other
  deriving DecidableEq

/-- The rules in force: who laid down the outline of the procedure (that there may be an investigation, who decides on it, who carries it out, to whom it is
reported) and who laid down the manner of carrying it out (calling and hearing witnesses, taking other evidence). -/
structure Rules where
  outline : Author
  manner : Author

def police (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o unutrašnjim poslovima Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article }

def constitution (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution
    act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17", article }

/-- Čl. 63 with 60 st. 1 and 61 st. 1. Conditions: oversight of the lawfulness of the work of the Ministry or the police, by the working body for security, in
either form. Content: that body, with the consent, lays down the manner. -/
def bodyPrescribes : Norm Case Rules :=
  { source := police "čl. 63"
    enacted := 20160115
    scope := fun s => s.organ = .securityBody ∧ s.policeWork = true
    deontic := .duty fun _ c => c.manner = .bodyWithConsent }

/-- Ustav čl. 22 st. 2 with st. 1. Conditions: an investigation by the Assembly or one of its committees, about questions that arose within the Canton, in which
one of the persons or bodies named took part. Content: the Assembly regulates the procedure, outline and manner. -/
def assemblyRegulates : Norm Case Rules :=
  { source := constitution "čl. 22 st. 2"
    enacted := 19960311
    scope := fun s => s.form = .investigation ∧ s.withinCanton = true ∧ s.officialTookPart = true
    deontic := .duty fun _ c => c.outline = .assembly ∧ c.manner = .assembly }

/-- The working body decides on an investigation into an operation of the cantonal Police Administration. -/
def witness : Case := ⟨.securityBody, .investigation, true, true, true⟩

theorem unsettled :
    ¬ Settled bodyPrescribes assemblyRegulates ∧ ¬ Settled assemblyRegulates bodyPrescribes :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict.** The Assembly's working body for security has read the reports and decides that an operation of the Police Administration be investigated and
witnesses heard. Čl. 63 has the working body lay down how; čl. 22 st. 2 of the Constitution has the Assembly do so by a special regulation. The manner of the
investigation has one author, so no set of rules meets both. -/
theorem conflict : GenuineConflict bodyPrescribes assemblyRegulates := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨h, _, h'⟩
  rw [h] at h'
  cases h'

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails assemblyRegulates bodyPrescribes witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by decide : ¬ Rank.law = Rank.constitution)
  | posterior => exact absurd hp.2.1 (by decide : ¬ Rank.law = Rank.constitution)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h

/-- Control: čl. 60 supervision without an investigation is outside čl. 22 of the Constitution. -/
theorem no_collision_in_review {s : Case} (h : s.form = .review) : ¬ Collide bodyPrescribes assemblyRegulates s := by
  intro ⟨_, hb, _⟩
  have h' := hb.1.1
  rw [h] at h'
  cases h'

/-- Control: čl. 22 st. 2 if the outline by the Assembly is enough and the manner may be left to a committee. -/
def outlineSuffices : Norm Case Rules :=
  { assemblyRegulates with deontic := .duty fun _ c => c.outline = .assembly }

theorem no_conflict_if_outline_suffices : ¬ GenuineConflict bodyPrescribes outlineSuffices :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨.assembly, .bodyWithConsent⟩ ⟨rfl, rfl⟩

/-- Control: čl. 22 if an investigation the working body for security orders under čl. 61 were none of the Assembly 'ili njeni odbori'. -/
def notCommittee : Norm Case Rules :=
  { assemblyRegulates with scope := fun s => assemblyRegulates.scope s ∧ s.organ ≠ .securityBody }

theorem no_conflict_if_not_committee : ¬ GenuineConflict bodyPrescribes notCommittee :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.1.2 ha.1.1

end BihLaw.Findings.Bih3013CrossCheck
