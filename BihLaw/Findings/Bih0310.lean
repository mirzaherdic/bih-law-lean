import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0310: competition for a post outside teaching only when the need is at least half of full time (RS Pravilnik o normativima i standardima za finansiranje srednjih škola 109/23, čl. 16) vs a fixed-term competition may be announced even for less than a quarter of full time (Zakon o srednjem obrazovanju i vaspitanju čl. 106 st. 7)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 106 is the 2018 text) and
the Minister's Правилник о нормативима и стандардима за финансирање средњих школа (Službeni glasnik Republike Srpske
109/23, Исправка 5/24, which touched only čl. 11; the Ministry's unsigned copy), adopted under čl. 158 st. 7 of the law.
Formalized in MH-493.

Law čl. 106 st. 1: 'Direktor raspisuje javni konkurs za upražnjeno radno mjesto nastavnika, stručnog saradnika,
sekretara i računovođe, obavezno posredstvom Zavoda za zapošljavanje Republike Srpske.'
Law čl. 106 st. 3: 'Konkurs za upražnjeno radno mjesto raspisuje se na određeno ili neodređeno vrijeme.'
Law čl. 106 st. 6: 'Konkurs za upražnjeno radno mjesto na neodređeno vrijeme može se raspisati samo u slučaju kada
postoji potreba za angažovanjem radnika na najmanje pola radnog vremena.'
Law čl. 106 st. 7: 'Konkurs za prijem radnika na određeno vrijeme može se raspisati i za manje od jedne četvrtine
radnog vremena.'
Law čl. 105 st. 1: the stručni saradnici are 'pedagog, psiholog, koordinator praktične nastave, socijalni radnik i
bibliotekar'.
Rulebook čl. 9 st. 1: 'Школа има систематизована радна мјеста ван наставе за: 1) директора, 2) педагога, 3) психолога,
4) секретара и 5) рачуновођу.'
Rulebook čl. 16: 'Конкурс за упражњено радно мјесто ван наставе може се расписати само у случају када постоји потреба за
ангажовањем радника на најмање пола радног времена.'

Modelling choices.
* Situation: a competition the director of an RS public secondary school founded by the Republic (rulebook čl. 2 st. 2)
  is about to announce: the post, whether it is fixed-term, and the need in per cent of full time. Conduct: announcing
  the competition or not.
* Law čl. 106 st. 7 is a permission: a fixed-term competition 'može se raspisati i za manje od jedne četvrtine', so a
  fixed-term competition is allowed whatever the share of full time, the smallest shares included. Its scope is the
  competitions of st. 1 (teacher, stručni saradnik, secretary, accountant).
* Rulebook čl. 16 is a prohibition: 'може се расписати само у случају када …' allows the competition only where the need
  is at least half of full time, so below half it may not be announced. It covers every vacant post outside teaching,
  fixed-term or not; čl. 9 st. 1 names the pedagogue, the psychologist, the secretary and the accountant among them.
  The rulebook's restriction to public schools the Republic finances is put in the situation (the witness is one),
  not only in the rulebook's scope.
* Reading: the words of čl. 16 address the competition ('Конкурс … може се расписати само'), not the financing of the
  post; a reading of čl. 16 as a mere condition of Republic financing would remove the collision (doubt in the finding).
* No priority clause: neither text yields; the rulebook has no 'osim ako zakonom …'. Bylaw against law: specialis and
  posterior do not reach across ranks (`unsettled_of_rank_ne`); *lex superior* names the law but does not settle.
-/

namespace BihLaw.Findings.Bih0310

/-- The posts of law čl. 106 st. 1, with the stručni saradnici of čl. 105 st. 1 split as the rulebook's čl. 9 st. 1 lists
them. -/
inductive Post where
  | teacher
  | pedagogue
  | psychologist
  | otherAssociate
  | secretary
  | accountant
  deriving DecidableEq, Repr

/-- The post is outside teaching in the rulebook's sense (čl. 9 st. 1 tač. 2–5; the other professional associates,
čl. 9 st. 2 tač. 1). -/
def Post.outsideTeaching : Post → Bool
  | .teacher => false
  | _ => true

/-- A competition for a vacant post in an RS public secondary school founded by the Republic. -/
structure Competition where
  post : Post
  /-- The competition is for employment for a fixed term (law čl. 106 st. 3, 7). -/
  fixedTerm : Bool
  /-- The need for the worker, in per cent of full time. -/
  needPercent : Nat
  deriving Repr

/-- Whether the director announces the competition. -/
inductive Announce where
  | announce
  | refrain
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := "čl. 106 st. 7" }

def rulebookSrc : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о нормативима и стандардима за финансирање средњих школа",
    gazette := "Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка)", article := "čl. 16" }

/-- Law čl. 106 st. 7: "Konkurs za prijem radnika na određeno vrijeme može se raspisati i za manje od jedne četvrtine
radnog vremena." (with st. 1: the competitions for posts of teacher, stručni saradnik, secretary and accountant).

Conditions encoded: a competition of st. 1 (every post of the type) for a fixed term; no condition on the share of full
time. Allows: announcing it. -/
def fixedTermAnyShare : Norm Competition Announce :=
  { source := lawSrc
    scope := fun c => c.fixedTerm = true
    deontic := .permission fun _ a => a = .announce }

/-- Rulebook čl. 16: "Конкурс за упражњено радно мјесто ван наставе може се расписати само у случају када постоји
потреба за ангажовањем радника на најмање пола радног времена."

Conditions encoded: a vacant post outside teaching (čl. 9), fixed-term or not, where the need is below half of full time.
Compliant: the competition is not announced. -/
def halfTimeOnly : Norm Competition Announce :=
  { source := rulebookSrc
    scope := fun c => c.post.outsideTeaching = true ∧ c.needPercent < 50
    deontic := .duty fun _ a => a = .refrain }

/-- Witness: a small Republic school needs a psychologist for 20 % of full time for one school year and wants to announce
a fixed-term competition. -/
def witness : Competition := { post := .psychologist, fixedTerm := true, needPercent := 20 }

theorem collide : Collide fixedTermAnyShare halfTimeOnly witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .announce, rfl, fun h => Announce.noConfusion h⟩

/-- The witness in words: a public secondary school founded by the Republic needs a psychologist (a stručni saradnik,
law čl. 105 st. 1; a post outside teaching, rulebook čl. 9 st. 1 tač. 3) for 20 % of full time, less than a quarter,
for one school year. Law čl. 106 st. 7 allows a fixed-term competition 'i za manje od jedne četvrtine radnog vremena';
rulebook čl. 16 allows a competition for a post outside teaching only where the need is at least half of full time.
Announcing the competition is allowed by the law and forbidden by the rulebook. The rulebook is a bylaw of the law and
neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict fixedTermAnyShare halfTimeOnly :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The collision is not confined to shares under a quarter: every fixed-term competition for a post outside teaching
with a need below half of full time collides. -/
theorem collide_below_half (c : Competition) (hf : c.fixedTerm = true) (ho : c.post.outsideTeaching = true)
    (hn : c.needPercent < 50) : Collide fixedTermAnyShare halfTimeOnly c :=
  ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl ⟨ho, hn⟩,
    .announce, rfl, fun h => Announce.noConfusion h⟩

/-- For a post of indefinite duration the rulebook only repeats the law's own st. 6: the law's fixed-term permission
does not reach it, so no collision with st. 7 there. -/
theorem no_collision_indefinite (c : Competition) (hf : c.fixedTerm = false) :
    ¬ Collide fixedTermAnyShare halfTimeOnly c := by
  intro ⟨ha, _, _⟩
  have h : c.fixedTerm = true := ha.1
  rw [h] at hf
  cases hf

end BihLaw.Findings.Bih0310
