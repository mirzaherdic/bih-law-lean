import BihLaw.Defeasible

/-!
# BIH-2266, blind cross-check (MH-1972)

Independent second formalization, from the claim and the corpus text only. A prisoner commits in prison an offence punishable by a fine or
by up to a year of imprisonment. ZIKS čl. 95 punishes that offence with the penalty for a serious disciplinary offence; KZ čl. 56 has the
court impose a criminal sentence, joint with the earlier one (st. 1) or separate from it (st. 2).

Until 2010 the KZ said the same as čl. 95: its čl. 56 st. 3 read 'Prema osuđenom koji za vrijeme izdržavanja kazne zatvora, kazne
dugotrajnog zatvora ili kazne maloljetničkog zatvora učini krivično djelo za koje zakon propisuje novčanu kaznu ili kaznu zatvora do jedne
godine, primijenit će se disciplinska mjera' (36/03). 42/10 čl. 26 deleted it ('U članu 56. stav (3) briše se'). ZIKS čl. 95 stayed, also
when 42/11 and 39/24 amended that law. So nothing in the KZ now takes these offences out of st. 1 and 2.
-/

namespace BihLaw.Findings.Bih2266CrossCheck

/-- The Zakon o izvršenju krivičnih sankcija FBiH, at the article given. -/
def ziks (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
    article }

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- When the offence tried was committed, seen from the earlier sentence. -/
inductive Time where
  /-- 'prije nego što je započela izdržavanje kazne po ranijoj osudi' -/
  | beforeServing
  /-- 'za vrijeme izdržavanja kazne zatvora, kazne dugotrajnog zatvora ili kazne maloljetničkog zatvora'. ZIKS čl. 10 calls all three
  'kazna zatvora'. -/
  | whileServing
  /-- after the sentence was served -/
  | afterServing
  deriving DecidableEq

/-- The penalty the law lays down for the offence. -/
structure Penalty where
  fine : Bool
  /-- the longest imprisonment laid down, in months; 0 where none is -/
  prisonMax : Nat

/-- 'propisana novčana kazna ili kazna zatvora do godinu dana' (ZIKS čl. 95). -/
def Penalty.Minor (p : Penalty) : Prop := (p.fine = true ∨ 0 < p.prisonMax) ∧ p.prisonMax ≤ 12

/-- An adult already sentenced to imprisonment is found to have committed another offence, and the answer to it is to be given. The case is
before the court ('ako se osuđenoj osobi sudi'): ZKP čl. 18 obliges the prosecutor to prosecute. That holds of every situation here, so it
narrows neither norm. No ground to release from punishment is present. -/
structure Situation where
  time : Time
  /-- 'učini u ustanovi' -/
  inInstitution : Bool
  penalty : Penalty

/-- The penalties for serious disciplinary offences (ZIKS čl. 96 st. 2): 'novčana kazna' or 'upućivanje u samicu do 20 dana'. -/
inductive Disciplinary where
  | fine
  | solitary (days : Nat)

def Disciplinary.Lawful : Disciplinary → Prop
  | .fine => True
  | .solitary d => d ≤ 20

/-- The criminal sentences of KZ čl. 56: 'jedinstvenu kaznu' (st. 1), 'kaznu neovisno od ranije izrečene kazne' (st. 2). -/
inductive Sentence where
  | joint
  | separate

/-- What is imposed for the new offence. Both fields may be filled, so that the two punishments exclude each other only where a norm says so. -/
structure Response where
  disciplinary : Option Disciplinary
  sentence : Option Sentence

def Response.HasDisciplinary (r : Response) : Prop := ∃ d, r.disciplinary = some d ∧ d.Lawful

/-- ZIKS čl. 95: 'Ako osuđena osoba za vrijeme izdržavanja kazne zatvora učini u ustanovi novo krivično djelo za koje je propisana novčana
kazna ili kazna zatvora do godinu dana, kaznit će se kaznom predviđenom za teški disciplinski prekršaj.'

The disciplinary penalty stands in place of the criminal one: the article lays down how the *offence* is punished, only for the lightest
offences, and čl. 94 st. 2 forbids punishing a prisoner 'dva puta za istu radnju'. `no_collision_if_additional` is the other reading.
In force on the eighth day after 23. 11. 1998 (čl. 239); no amendment touched it. -/
def disciplinaryOnly : Norm Situation Response where
  source := ziks "čl. 95, čl. 96 st. 2, čl. 94 st. 2"
  enacted := 19981201
  scope s := s.time = .whileServing ∧ s.inInstitution = true ∧ s.penalty.Minor
  deontic := .duty fun _ r => r.HasDisciplinary ∧ r.sentence = none

/-- KZ čl. 56 st. 1: 'Ako se osuđenoj osobi sudi za krivično djelo učinjeno prije nego što je započela izdržavanje kazne po ranijoj osudi,
ili za krivično djelo učinjeno za vrijeme izdržavanja kazne zatvora, … sud će izreći jedinstvenu kaznu'. St. 2: for an offence committed
while serving, 'sud će učinitelju izreći kaznu neovisno od ranije izrečene kazne ako se primjenom odredaba člana 53. ovog zakona ne bi mogla
ostvariti svrha kažnjavanja'. Which of the two the court chooses does not matter: either is a criminal sentence, and only a court imposes one
(ZKP čl. 2 st. 3). No limit by the gravity of the offence since 42/10. In force on 1. 8. 2003 (čl. 421). -/
def criminalSentence : Norm Situation Response where
  source := kz "čl. 56 st. 1, čl. 56 st. 2"
  enacted := 20030801
  scope s := s.time = .beforeServing ∨ s.time = .whileServing
  deontic := .duty fun s r => r.sentence = some .joint ∨ (s.time = .whileServing ∧ r.sentence = some .separate)

/-- A prisoner slightly injures a cellmate (KZ čl. 173 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'). -/
def cellmate : Situation := { time := .whileServing, inInstitution := true, penalty := { fine := true, prisonMax := 12 } }

/-- The same offence, committed before the prisoner began to serve the earlier sentence: only the KZ. -/
def earlier : Situation := { cellmate with time := .beforeServing, inInstitution := false }

/-- Čl. 95 is strictly narrower. -/
theorem special : PrevailsBy .specialis disciplinaryOnly criminalSentence :=
  ⟨rfl, rfl, fun _ h => Or.inr h.1, earlier, Or.inl rfl, by simp [disciplinaryOnly, earlier]⟩

/-- The KZ is later, whether dated by 36/03 or by 42/10. -/
theorem later : PrevailsBy .posterior criminalSentence disciplinaryOnly := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [criminalSentence, disciplinaryOnly, kz, ziks]

theorem collide : Collide disciplinaryOnly criminalSentence cellmate := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [disciplinaryOnly, cellmate, Penalty.Minor]),
    Norm.applies_of_no_exceptions rfl (Or.inr rfl), ?_⟩
  intro r ⟨⟨_, hn⟩, h⟩
  rcases h with h | ⟨_, h⟩ <;> rw [hn] at h <;> cases h

/-- The prisoner is serving a sentence, the act is done in the institution and carries a fine or up to a year: čl. 95 allows only the
disciplinary penalty. The offence was committed while serving: čl. 56 requires a criminal sentence. The special law is the earlier one and the
general law the later one, and neither has a clause on the other. -/
theorem conflict : GenuineConflict disciplinaryOnly criminalSentence :=
  ⟨cellmate, collide, unsettled_specialis_posterior special later⟩

/-! ## Controls -/

/-- The KZ with the offences of čl. 95 taken out by the provision `src`. -/
def criminalSentenceExcept (src : Source) : Norm Situation Response :=
  { criminalSentence with
    exceptions := [{ source := src, holds := fun s => s.time = .whileServing ∧ s.penalty.Minor }] }

theorem not_genuine_if_excepted (src : Source) : ¬ GenuineConflict disciplinaryOnly (criminalSentenceExcept src) := by
  intro ⟨s, h⟩
  have ha : disciplinaryOnly.scope s := h.1.1.1
  exact not_genuine_of_defeated (Or.inr ⟨{ source := src, holds := fun s => s.time = .whileServing ∧ s.penalty.Minor },
    List.mem_singleton.2 rfl, And.intro ha.1 ha.2.2⟩) h

/-- Until 42/10 deleted čl. 56 st. 3 the two laws agreed: the conflict arose with the deletion. -/
theorem no_conflict_before_2010 :
    ¬ GenuineConflict disciplinaryOnly (criminalSentenceExcept (kz "čl. 56 st. 3 (36/03, deleted by 42/10 čl. 26)")) :=
  not_genuine_if_excepted _

/-- ZKP čl. 18 ends 'osim ako zakonom nije drugačije propisano'. If čl. 95 were such a law, no such case could lawfully reach the court and
nothing would collide. Not adopted: čl. 95 does not speak of prosecution, čl. 56 has no such clause, and the KZ dropped the rule in 2010. -/
theorem no_conflict_if_prosecution_barred :
    ¬ GenuineConflict disciplinaryOnly (criminalSentenceExcept (ziks "čl. 95")) :=
  not_genuine_if_excepted _

/-- The other reading of čl. 95: a disciplinary penalty beside the criminal sentence. -/
def disciplinaryToo : Norm Situation Response :=
  { disciplinaryOnly with deontic := .duty fun _ r => r.HasDisciplinary }

theorem no_collision_if_additional (s : Situation) : ¬ Collide disciplinaryToo criminalSentence s :=
  fun ⟨_, _, h⟩ =>
    h { disciplinary := some .fine, sentence := some .joint } (And.intro ⟨Disciplinary.fine, rfl, trivial⟩ (Or.inl rfl))

end BihLaw.Findings.Bih2266CrossCheck
