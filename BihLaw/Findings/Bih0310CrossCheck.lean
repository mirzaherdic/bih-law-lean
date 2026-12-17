import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0310, cross-check (MH-497)

Second formalization, written without reading `BihLaw.Findings.Bih0310` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26
applied by hand) and `corpus/rs/pravilnik-o-normativima-i-standardima-za-finansiranje-srednjih-skola/`
(109/23 with the Исправка 5/24, the Ministry's copy).

**The bylaw.** Правилник о нормативима и стандардима за финансирање средњих школа (109/23, 5/24),
adopted under the law's čl. 158 st. 7:

* čl. 1: "Овим правилником прописују се нормативи и стандарди за финансирање средњих школа (у даљем
  тексту: школа)."
* čl. 2 st. 2: "Из буџета Републике финансирају се јавне школе чији је оснивач Република и које су
  уписане у мрежу школа." The witness is such a school, so whatever the bylaw's reach over other
  schools, it reaches this one.
* čl. 9 st. 1: "Школа има систематизована радна мјеста ван наставе за: 1) директора, 2) педагога,
  3) психолога, 4) секретара и 5) рачуновођу." So the secretary's post is a post outside teaching.
* čl. 16: "Конкурс за упражњено радно мјесто ван наставе може се расписати само у случају када
  постоји потреба за ангажовањем радника на најмање пола радног времена." No distinction between a
  fixed-term and an indefinite engagement, and no reference to the law that could carve one out.

**The law.** Zakon o srednjem obrazovanju i vaspitanju, čl. 106:

* st. 1: "Direktor raspisuje javni konkurs za upražnjeno radno mjesto nastavnika, stručnog saradnika,
  sekretara i računovođe, obavezno posredstvom Zavoda za zapošljavanje Republike Srpske."
* st. 3: "Konkurs za upražnjeno radno mjesto raspisuje se na određeno ili neodređeno vrijeme."
* st. 6: "Konkurs za upražnjeno radno mjesto na neodređeno vrijeme može se raspisati samo u slučaju
  kada postoji potreba za angažovanjem radnika na najmanje pola radnog vremena."
* st. 7: "Konkurs za prijem radnika na određeno vrijeme može se raspisati i za manje od jedne
  četvrtine radnog vremena."

Read together, st. 6 limits the half-time floor to indefinite engagements and st. 7 allows a fixed-term
competition for any share of working time ('i za manje od jedne četvrtine': even below a quarter).
Preconditions of a competition the law sets elsewhere are encoded in the permission as well, so the
witness meets them: čl. 107 st. 1 (before a competition for the workers of čl. 106 st. 1 the director
must first redeploy teachers without a full norm; done or nothing to redeploy) and čl. 132 st. 3 t. 14
(the director "prije raspisivanja konkursa za upražnjeno radno mjesto informiše aktiv direktora o
slobodnim radnim mjestima i traži saglasnost aktiva direktora za raspisivanje konkursa").

**The collision.** A public school founded by the Republika Srpska needs a secretary on a fixed-term
basis for 20 % of full working time. The law allows the director to announce the fixed-term competition
(st. 7, 20 % is below a quarter, the very case it names); the bylaw forbids any competition for a post
outside teaching below half-time (čl. 16). A permission of the law against a prohibition of its bylaw,
neither yielding to the other: genuine (`unsettled_of_rank_ne`); the law is the one to apply
(`law_prevails`).

**Readings.**

* St. 7 is read with st. 1: the competitions of čl. 106 are those for teachers, stručni saradnici,
  secretaries and accountants (other workers are recruited as the school's act says, čl. 125 st. 5). The
  permission is restricted to those posts; the restriction only narrows it, and the secretary is in it.
* The need is measured as a share of full working time in whole percent; 'pola radnog vremena' is 50,
  'jedna četvrtina' 25. 20 is below both, whatever the rounding.
* The bylaw's čl. 16 is read as written, a prohibition ('може се расписати само'), not as a condition of
  financing only (čl. 17 is the financing condition, and it names qualifications, not working time).
-/

namespace BihLaw.Findings.Bih0310CrossCheck

open BihLaw

/-- The posts that matter here: those of law čl. 106 st. 1 and bylaw čl. 9 st. 1, and the rest. -/
inductive Post where
  | teacher | director | pedagogue | psychologist | secretary | accountant
  /-- another stručni saradnik (coordinator of practical training, social worker, librarian) -/
  | otherAssociate
  /-- any other worker (cleaner, caretaker, administrative worker …) -/
  | otherWorker
  deriving Repr, DecidableEq

/-- Bylaw čl. 9 st. 1 and 2: a post outside teaching ('радно мјесто ван наставе'). -/
def Post.outsideTeaching : Post → Bool
  | .teacher => false
  | _ => true

/-- Law čl. 106 st. 1: the posts filled by the director's public competition (nastavnik, stručni
saradnik, sekretar, računovođa; pedagogue and psychologist are stručni saradnici, čl. 9 st. 2 t. 1 of
the bylaw lists them so). -/
def Post.lawCompetition : Post → Bool
  | .teacher | .pedagogue | .psychologist | .otherAssociate | .secretary | .accountant => true
  | .director | .otherWorker => false

/-- A school about to fill a post by competition. -/
structure Situation where
  /-- a public school founded by the Republika Srpska and entered in the network (bylaw čl. 2 st. 2) -/
  republicPublicSchool : Bool
  post : Post
  /-- the post is vacant ('upražnjeno') -/
  vacant : Bool
  /-- the engagement sought is fixed-term ('na određeno vrijeme') -/
  fixedTerm : Bool
  /-- the need for the worker, in whole percent of full working time -/
  needPercent : Nat
  /-- law čl. 107 st. 1: the redeployment of teachers it requires is done, or there is none to do -/
  redeploymentDone : Bool
  /-- law čl. 132 st. 3 t. 14: the aktiv direktora consented to the competition -/
  aktivConsent : Bool
  deriving Repr, DecidableEq

/-- Whether the director announces the competition. -/
structure Conduct where
  announce : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о нормативима и стандардима за финансирање средњих школа",
    gazette := "Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка)", article }

/-- Law čl. 106 st. 7 (with st. 1, čl. 107 st. 1, čl. 132 st. 3 t. 14): "Konkurs za prijem radnika
na određeno vrijeme može se raspisati i za manje od jedne četvrtine radnog vremena." Conditions: a
vacant post of st. 1, a fixed-term engagement, the redeployment of čl. 107 done and the aktiv's
consent given; any share of working time. Permission: announce the competition. -/
def fixedTermAllowed : Norm Situation Conduct :=
  { source := lawSrc "čl. 106 st. 7",
    scope := fun s => s.post.lawCompetition = true ∧ s.vacant = true ∧ s.fixedTerm = true ∧
      s.redeploymentDone = true ∧ s.aktivConsent = true,
    deontic := .permission fun _ c => c.announce = true }

/-- Bylaw čl. 16 (with čl. 2 st. 2, čl. 9 st. 1): "Конкурс за упражњено радно мјесто ван наставе може
се расписати само у случају када постоји потреба за ангажовањем радника на најмање пола радног
времена." Conditions: a vacant post outside teaching in a school the bylaw finances. Duty: announce a
competition only if the need is at least half of full working time. -/
def halfTimeOnly : Norm Situation Conduct :=
  { source := bylawSrc "čl. 16",
    scope := fun s => s.republicPublicSchool = true ∧ s.post.outsideTeaching = true ∧ s.vacant = true,
    deontic := .duty fun s c => c.announce = true → 50 ≤ s.needPercent }

/-- A fixed-term secretary for 20 % of full working time in a public school of the Republika Srpska,
redeployment done and the aktiv's consent given. -/
def witness : Situation :=
  { republicPublicSchool := true, post := .secretary, vacant := true, fixedTerm := true,
    needPercent := 20, redeploymentDone := true, aktivConsent := true }

theorem collide : Collide fixedTermAllowed halfTimeOnly witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  intro h
  have : 50 ≤ 20 := h rfl
  omega

/-- The school needs a fixed-term secretary for 20 % of full time. The law allows the competition
(čl. 106 st. 7, even below a quarter); the bylaw forbids it below half-time (čl. 16). A bylaw against
its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict fixedTermAllowed halfTimeOnly :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails fixedTermAllowed halfTimeOnly witness :=
  (superior_beats_posterior (a := fixedTermAllowed) (b := halfTimeOnly) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: an indefinite engagement at 20 % is outside the law's permission, so there is no
collision in it (the law's st. 6 and the bylaw agree there). -/
theorem no_collision_indefinite :
    ¬ Collide fixedTermAllowed halfTimeOnly { witness with fixedTerm := false } := by
  intro ⟨h, _, _⟩
  exact absurd h.1.2.2.1 (by decide)

end BihLaw.Findings.Bih0310CrossCheck
