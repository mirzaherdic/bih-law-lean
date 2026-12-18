import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0465, cross-check (MH-582)

Second formalization, written without reading `BihLaw.Findings.Bih0465` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`. Paragraphs of both acts are
not numbered in the text and are cited by position.

**Law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26), čl. 77a
(inserted by 1/13):

* st. 1: "Županijski ministar zdravstva može vježbenički staž obavljen u inozemstvu priznati u cijelosti ili
  djelomice, ako program vježbeničkog staža proveden u inozemstvu bitno ne odstupa od programa koji je važeći na
  teritoriju Županije Posavske."
* st. 2: "Županijski ministar zdravstva utvrđuje rješenjem priznavanje vježbeničkog staža iz stavka 1. ovoga
  članka koje je konačno u upravnom postupku i protiv kojeg se može pokrenuti upravni spor."
* st. 5: the minister regulates by a rulebook "uvjete i način priznavanja vježbeničkog staža i stručnog ispita
  zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u
  inozemstvu".

"Konačno u upravnom postupku" is defined by the Zakon o upravnom postupku (Službene novine Federacije BiH 2/98,
48/99, 61/22), which cantonal administration bodies apply (čl. 1 st. 1), čl. 12: "Rješenje protiv kojeg se ne
može izjaviti redovno pravno sredstvo (žalba) u upravnom postupku (konačno u upravnom postupku) …".

*Reading.* St. 2 makes the minister's decision on recognizing a traineeship done abroad final: no appeal lies
against it; the only remedy is an administrative dispute. St. 2 covers every such decision of st. 1, whatever
the worker's level of education. Encoded as a duty: the decision is not open to appeal.

**Bylaw.** Pravilnik o uvjetima i načinu priznavanja vježbeničkog staža i stručnog ispita zdravstvenih
djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu (Narodne novine
Županije Posavske 9/13; made under čl. 77a st. 5):

* čl. 5 st. 1: "Ministar zdravstva, rada i socijalne politike Županije Posavske (u daljnjem tekstu: Ministar)
  obavlja priznavanje vježbeničkog staža za zdravstvene djelatnike više i srednje stručne spreme."
* čl. 6 st. 1: "… Ministar donosi rješenje o priznavanju vježbeničkog staža."
* čl. 6 st. 2: "Protiv Rješenja iz stava 1. ovog članka može se izjaviti žalba Drugostupanjskoj upravnoj
  komisiji Županije Posavske u roku od 15 dana od dana prijema."

*Reading.* The bylaw's minister (of health, labour and social policy) is the law's "županijski ministar
zdravstva", and its "rješenje o priznavanju vježbeničkog staža" is the decision of čl. 77a st. 2 for workers of
higher (viša) and secondary education. Čl. 6 st. 2 opens an appeal against it. Encoded as a permission: the
decision may be appealed. No clause of either text yields to the other.

*Added after the comparison (MH-582).* Bylaw čl. 10: "Zahtjevi podnijeti za priznavanje vježbeničkog
staža,odnosno stručnog ispita, prije stupanja na snagu ovog Pravilnika, riješit će se suglasno ranijim propisima koji
su bili u primjeni prije stupanja na snagu ovog Pravilnika." The first module has it as an exception of the bylaw's
permission; this module left it out when written blind and now carries it the same way (`earlierRequest`). The
witness's request was made after the bylaw entered into force.

**Conduct.** Whether an appeal (the ordinary remedy) lies against the decision.
-/

namespace BihLaw.Findings.Bih0465CrossCheck

open BihLaw

/-- Level of education of the health worker. -/
inductive Education where
  | university
  | higher
  | secondary
  deriving Repr, DecidableEq

/-- A decision on a health worker's traineeship done abroad. -/
structure Situation where
  /-- the decision is the cantonal minister's decision recognizing (wholly or in part) a traineeship
  ("vježbenički staž") done abroad (law čl. 77a st. 1, 2; bylaw čl. 5 st. 1, čl. 6 st. 1) -/
  ministerRecognitionDecision : Bool
  education : Education
  /-- the request was made before the bylaw entered into force (bylaw čl. 10; added after the comparison) -/
  requestBeforeBylaw : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- an appeal lies against the decision -/
  appealAvailable : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Pravilnik o uvjetima i načinu priznavanja vježbeničkog staža i stručnog ispita zdravstvenih " ++
      "djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu",
    gazette := "Narodne novine Županije Posavske 9/13", article }

/-- Bylaw čl. 10: requests made before the bylaw entered into force "riješit će se suglasno ranijim propisima"
(added after the comparison). -/
def earlierRequest : Exception Situation :=
  { source := pravilnik "čl. 10", holds := fun s => s.requestBeforeBylaw = true }

/-- Law čl. 77a st. 2: the minister's decision on recognizing a traineeship done abroad "je konačno u upravnom
postupku" (ZUP čl. 12: no appeal lies). Condition: such a decision. Duty: no appeal. -/
def lawFinal : Norm Situation Conduct :=
  { source := zakon "čl. 77a st. 2",
    scope := fun s => s.ministerRecognitionDecision = true,
    deontic := .duty fun _ c => c.appealAvailable = false }

/-- Bylaw čl. 6 st. 2: "Protiv Rješenja iz stava 1. ovog članka može se izjaviti žalba Drugostupanjskoj upravnoj
komisiji Županije Posavske". Conditions: the minister's decision recognizing a traineeship done abroad, for a
worker of higher or secondary education (čl. 5 st. 1). Permission: an appeal. Exception: čl. 10. -/
def bylawAppeal : Norm Situation Conduct :=
  { source := pravilnik "čl. 6 st. 2",
    scope := fun s => s.ministerRecognitionDecision = true ∧
      (s.education = .higher ∨ s.education = .secondary),
    exceptions := [earlierRequest],
    deontic := .permission fun _ c => c.appealAvailable = true }

/-- A nurse of secondary education asks for recognition of a traineeship done abroad; the minister decides. -/
def witness : Situation :=
  { ministerRecognitionDecision := true, education := .secondary, requestBeforeBylaw := false }

theorem bylaw_applies (s : Situation) (h : bylawAppeal.scope s) (hr : s.requestBeforeBylaw = false) :
    bylawAppeal.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [bylawAppeal, List.mem_singleton] at he
  subst he
  simp [earlierRequest, hr]

theorem clash (s : Situation) : Deontic.Clash lawFinal.deontic bylawAppeal.deontic s :=
  ⟨⟨true⟩, rfl, Bool.noConfusion⟩

theorem unsettled : ¬ Settled lawFinal bylawAppeal ∧ ¬ Settled bylawAppeal lawFinal :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a nurse with secondary education whose traineeship done abroad the cantonal minister recognizes
in part by a decision. The law makes that decision final in the administrative procedure (čl. 77a st. 2: no
appeal, only an administrative dispute); the bylaw lets the nurse appeal it to the Drugostupanjska upravna
komisija within 15 days (čl. 6 st. 2). A bylaw against its law: genuine. -/
theorem conflict : GenuineConflict lawFinal bylawAppeal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, bylaw_applies witness ⟨rfl, Or.inr rfl⟩ rfl,
      clash witness⟩,
    unsettled⟩

/-- Control: for a university-educated worker the bylaw does not apply; no collision. -/
theorem no_collision_university :
    ¬ Collide lawFinal bylawAppeal { witness with education := .university } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  rcases h with h | h <;> exact absurd h (by decide)

/-- Control (added after the comparison): a request made before the bylaw entered into force is decided under the
earlier rules (bylaw čl. 10); no collision. -/
theorem no_collision_earlier_request :
    ¬ Collide lawFinal bylawAppeal { witness with requestBeforeBylaw := true } :=
  fun h => h.2.1.2 earlierRequest (by simp [bylawAppeal]) rfl

end BihLaw.Findings.Bih0465CrossCheck
