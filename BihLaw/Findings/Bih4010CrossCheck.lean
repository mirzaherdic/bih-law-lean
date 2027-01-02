import BihLaw.Defeasible

/-!
# BIH-4010, cross-check (MH-3947)

Second formalization, written from the claim and the articles' text only.

Zakon o socijalnoj zaštiti … (Kanton Sarajevo):
* čl. 113 st. 1: "Za direktora ustanove može biti imenovana osoba koja ispunjava slijedeće uvjete: … da nije osuđivan za
  krivično djelo koje je nespojivo sa obavljanjem dužnosti direktora, …";
* čl. 115 st. 1: the same for "predsjednika i člana upravnog odbora ustanove i predsjednika i člana nadzornog odbora
  ustanove", beside the general conditions of the federal law on appointments (12/03 čl. 7, which has no bar on convictions
  but that of čl. IX.1 of the Constitution of BiH).
Neither names a sanction or a time.

Krivični zakon FBiH:
* čl. 121 st. 1: after a prison sentence served, remitted or time-barred, convicted persons "uživaju sva prava … i mogu
  sticati sva prava, osim onih koja su im ograničena sigurnosnom mjerom ili nastupanjem pravne posljedice osude";
* čl. 118 st. 2 tač. a: "zabrana vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim
  pravnim osobama" is a consequence that bars the acquiring of a right;
* čl. 119 st. 2: such a bar lasts "najduže deset godina od dana izdržane, oproštene ili zastarjele kazne";
* čl. 117 st. 2: none after a fine, a court admonition, a suspended sentence or a release from punishment;
* čl. 120 st. 2: a court may end the bar after three years; čl. 14 st. 1: all offences laid down by laws in the Federation;
* čl. 125 st. 1 tač. f, st. 7: over five to ten years of prison is erased after fifteen years, and only then is the person
  taken as not convicted.
-/

namespace BihLaw.Findings.Bih4010CrossCheck

/-- What the final decision of the criminal court imposed (Krivični zakon FBiH čl. 41, 59, 117 st. 2). -/
inductive Sanction where
  | prison
  | longTermPrison
  | fine
  | courtAdmonition
  | suspendedSentence
  | releasedFromPunishment
  deriving DecidableEq

/-- Čl. 117 st. 2: the sanctions after which no legal consequence can arise. -/
def Sanction.withoutConsequences : Sanction → Prop
  | .fine | .courtAdmonition | .suspendedSentence | .releasedFromPunishment => True
  | .prison | .longTermPrison => False

inductive Office where
  /-- Čl. 113 st. 1. -/
  | director
  /-- Čl. 115 st. 1: chair or member of the management or of the supervisory board. -/
  | boardSeat
  deriving DecidableEq

/-- A candidate for an office in a social care institution of Kanton Sarajevo. -/
structure Situation where
  office : Office
  /-- The person was finally convicted of an offence ('osuđivan'). -/
  convicted : Bool
  /-- The offence is laid down by a law in the Federation (Krivični zakon čl. 14 st. 1). -/
  underFederationLaw : Bool
  sanction : Sanction
  /-- The punishment has been served, remitted or is time-barred. -/
  punishmentEnded : Bool
  /-- Full years since then (0 when it has not ended). -/
  yearsSinceEnd : Nat
  /-- A court has ended the legal consequence (čl. 120 st. 2). -/
  endedByCourt : Bool
  /-- The conviction has been erased (čl. 125 st. 7). -/
  erased : Bool
  /-- A security measure still keeps the person from the office (čl. 76, 121 st. 1). -/
  securityMeasure : Bool
  /-- Every other condition of čl. 113 or 115 and of the law on appointments is met. -/
  otherConditionsMet : Bool

/-- What the body that appoints does with the candidate. -/
inductive Act where
  | appoint
  | refuse
  deriving DecidableEq

def directorSource : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
  gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
  article := "čl. 113 st. 1"

def officeSource : Office → Source
  | .director => directorSource
  | .boardSeat => { directorSource with article := "čl. 115 st. 1" }

def codeSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := "čl. 121 st. 1, čl. 119 st. 2, čl. 117 st. 2, čl. 118 st. 2 tač. a"

/-- Which offences are incompatible with the office: neither the law nor the rulebook on directors says. -/
def incompatible : Office → OpenTerm Situation
  | .director =>
    { term := "krivično djelo koje je nespojivo sa obavljanjem dužnosti direktora"
      source := officeSource .director
      decidedBy := "the institution's management board, which appoints the director, and the court that reviews the appointment"
      why := "the law does not say which offences are incompatible with the duty" }
  | .boardSeat =>
    { term := "krivično djelo koje je nespojivo sa obavljanjem dužnosti predsjednika i člana upravnog odbora ustanove i predsjednika i člana nadzornog odbora ustanove"
      source := officeSource .boardSeat
      decidedBy := "the founder, which appoints the boards, and the court that reviews the appointment"
      why := "the law does not say which offences are incompatible with the duty" }

/-- No bar follows from the conviction: none could arise (čl. 117 st. 2), or its longest time has run out (čl. 119 st. 2), or
a court has ended it (čl. 120 st. 2). -/
def NoBar (s : Situation) : Prop :=
  s.sanction.withoutConsequences ∨ (s.punishmentEnded = true ∧ (10 < s.yearsSinceEnd ∨ s.endedByCourt = true))

/-- 'Može biti imenovana osoba koja ispunjava slijedeće uvjete: … da nije osuđivan za krivično djelo koje je nespojivo …':
whoever was convicted of such an offence, and whose conviction is not erased, may not be appointed, whatever the sanction
and the time. -/
def bar (o : Office) : Norm Situation Act where
  source := officeSource o
  scope := fun s => s.office = o ∧ s.convicted = true ∧ s.erased = false ∧ (incompatible o).Holds s
  deontic := .duty fun _ c => c ≠ .appoint

/-- A person whose conviction carries no bar (any more) may acquire every right, a function in a legal person included, if no
security measure stands in the way and the other conditions of the office are met. -/
def code : Norm Situation Act where
  source := codeSource
  enacted := 20030801
  scope := fun s => s.convicted = true ∧ s.underFederationLaw = true ∧ NoBar s ∧ s.securityMeasure = false ∧
    s.otherConditionsMet = true
  deontic := .permission fun _ c => c = .appoint

/-- A candidate who embezzled money at work (čl. 384 st. 2, one to ten years), was sentenced to six years of prison and
served them twelve years ago. The conviction is erased only after fifteen years. -/
def witness (o : Office) : Situation where
  office := o
  convicted := true
  underFederationLaw := true
  sanction := .prison
  punishmentEnded := true
  yearsSinceEnd := 12
  endedByCourt := false
  erased := false
  securityMeasure := false
  otherConditionsMet := true

/-- The same candidate after a suspended sentence. -/
def witnessSuspended (o : Office) : Situation :=
  { witness o with sanction := .suspendedSentence, punishmentEnded := false, yearsSinceEnd := 0 }

theorem unsettled (o : Office) : ¬ Settled code (bar o) ∧ ¬ Settled (bar o) code :=
  unsettled_of_order_ne (by cases o <;> simp [code, bar, codeSource, officeSource, directorSource])
    (fun h => h) (fun h => h)

theorem collide_of {o : Office} {s : Situation} (ha : code.scope s) (hb : (bar o).scope s) : Collide code (bar o) s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, .appoint, rfl, fun h => h rfl⟩

theorem conflict_in (o : Office) (h : (incompatible o).Holds (witness o)) : GenuineConflict code (bar o) :=
  ⟨witness o, collide_of ⟨rfl, rfl, Or.inr ⟨rfl, Or.inl (by simp [witness])⟩, rfl, rfl⟩ ⟨rfl, rfl, rfl, h⟩, unsettled o⟩

/-- **The conflict (director).** Twelve years after the end of a prison sentence of six years, for an offence held to be
incompatible with the duty, the canton's law still bars the candidate; the code lets such a bar last ten years at most and
lets the person acquire every right after it. The conviction is not yet erased. Two legal orders, and no clause gives way. -/
theorem conflict (h : (incompatible .director).Holds (witness .director)) : GenuineConflict code (bar .director) :=
  conflict_in .director h

/-- The same for the chair or a member of a board (čl. 115 st. 1). -/
theorem conflict_board (h : (incompatible .boardSeat).Holds (witness .boardSeat)) :
    GenuineConflict code (bar .boardSeat) :=
  conflict_in .boardSeat h

/-- Čl. 117 st. 2 alone: after a suspended sentence no bar could arise at all. -/
theorem conflict_suspended (o : Office) (h : (incompatible o).Holds (witnessSuspended o)) :
    GenuineConflictAt code (bar o) (witnessSuspended o) :=
  ⟨collide_of ⟨rfl, rfl, Or.inl trivial, rfl, rfl⟩ ⟨rfl, rfl, rfl, h⟩, unsettled o⟩

/-! ## Controls -/

/-- If the offence is not incompatible with the duty, nothing collides. -/
theorem no_collision_if_compatible {o : Office} {s : Situation} (h : ¬ (incompatible o).Holds s) :
    ¬ Collide code (bar o) s :=
  fun hc => h hc.2.1.1.2.2.2

/-- Nor within ten years of the end of a prison sentence, unless a court has ended the bar. -/
theorem no_collision_within_ten_years {o : Office} {s : Situation} (hp : s.sanction = .prison)
    (hy : s.yearsSinceEnd ≤ 10) (hc : s.endedByCourt = false) : ¬ Collide code (bar o) s := by
  intro ⟨⟨⟨_, _, h, _⟩, _⟩, _⟩
  rcases h with h | ⟨_, h | h⟩
  · rw [hp] at h; exact h
  · exact Nat.not_lt.2 hy h
  · rw [hc] at h; cases h

/-- Nor once the conviction is erased. -/
theorem no_collision_if_erased {o : Office} {s : Situation} (h : s.erased = true) : ¬ Collide code (bar o) s := by
  intro ⟨_, ⟨⟨_, _, he, _⟩, _⟩, _⟩
  rw [h] at he; cases he

/-- The other reading: a clean record is a quality the office asks for, as schooling is, and no 'pravna posljedica osude'.
Čl. 118 st. 2 tač. a speaks against it: it names the ban on functions in legal persons as such a consequence, and a
condition worded 'da nije osuđivan' does nothing else. An inference, no clause. -/
def codeIfMereCondition (o : Office) : Norm Situation Act :=
  { code with exceptions := [⟨officeSource o, fun s => s.office = o⟩] }

theorem no_collision_if_mere_condition (o : Office) (s : Situation) : ¬ Collide (codeIfMereCondition o) (bar o) s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1.1

end BihLaw.Findings.Bih4010CrossCheck
