import BihLaw.Definitions

/-!
# BIH-4015: 'nosioci javnih funkcija' in the Una-Sana law on declaring officials' property, with the 'ostala imenovana lica' (čl. 1 st. 1) and without them (čl. 4 tač. n)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-3535. Text: 17/22, 10/23, 20/24; the words on the 'ostala imenovana lica' are of 20/24 (in force 3 August 2024).

* čl. 1 st. 1: '… obaveza izabranih i imenovanih dužnosnika, nosioca izvršnih funkcija, savjetnika, ostalih nosioca javnih funkcija i ostalih imenovanih lica (u daljem tekstu: nosioci javnih funkcija), rukovodećih državnih službenika …'
* čl. 4 tač. n: '„nosiocima javnih funkcija“ u smislu ovog zakona smatraju se lica iz tačke a) do d) ovog člana.' Tač. a to d are the elected officials, the holders of executive office, the advisers and the 'ostali nosioci javnih funkcija'.
* čl. 4 tač. g: '„ostalim imenovanim licima“ smatraju se lica zaposlena u institucijama iz tačke f) ovog člana imenovana u komisije ili radna tijela i koja ostvaruju godišnju naknadu … najmanje dvije prosječne plate …'.

An employee of a public institution whom its director appoints to commissions, with such yearly fees, is a 'nosilac javnih funkcija' by čl. 1 and not by čl. 4 tač. n (`defect`). It matters: čl. 22a st. 1 fines the 'nosilac javne funkcije'
and the managing civil servant.

**The reading** (`Reading`). The theorem rests on both as full definitions. If čl. 1 only names the circle roughly and čl. 4 tač. n decides (`glossaryDecides`), or tač. n is not exhaustive and was left behind by the amendment
(`scopeDecides`), one meaning remains. Signs in the act point both ways: čl. 9 counts the time of the 'lica iz člana 1.' from taking up a 'javna funkcija', and čl. 6 st. 6 speaks of 'lica iz člana 4.' who perform one, which fits the
wide meaning; čl. 11 st. 1 sets 'druga lica iz člana 1.' beside the 'nosilac javne funkcije', which fits the narrow one. No provision gives a rule for 'nosioci javnih funkcija' that names these persons among them, so unlike in BIH-0419
and BIH-4016 the act does not say which holds.
-/

namespace BihLaw.Findings.Bih4015

open BihLaw BihLaw.Definitions

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24", article }

inductive Term where
  /-- 'izabrani dužnosnici' -/
  | izabrani
  /-- 'nosioci izvršnih funkcija' -/
  | izvrsni
  /-- 'savjetnici' -/
  | savjetnik
  /-- 'ostali nosioci javnih funkcija' -/
  | ostaliNosilac
  /-- 'ostala imenovana lica' -/
  | ostaloImenovano
  /-- 'nosioci javnih funkcija' -/
  | nosilac
  deriving DecidableEq, Repr

/-- A person, with the facts the definitions ask about. -/
structure Lice where
  /-- tač. a: a member of the cantonal Assembly or of a city or municipal council -/
  zastupnikIliVijecnik : Bool
  /-- tač. b: one of the offices it names, members of 'skupština, upravnih i nadzornih odbora' included -/
  izvrsnaFunkcija : Bool
  /-- tač. b, end: 'izabrana i imenovana', or with the consent of, the cantonal legislature, a council, the Government or a mayor -/
  imenovanOdVlasti : Bool
  /-- tač. c: appointed as adviser under special rules, to a person of the kind `izabrani` or `izvrsni` -/
  imenovanSavjetnik : Bool
  /-- tač. d: one of the offices it names (cantonal and municipal attorneys, heads of the police administration) -/
  pravobranilacIliPolicija : Bool
  /-- čl. 1 st. 1: an 'imenovani dužnosnik', which čl. 4 does not define -/
  imenovaniDuznosnik : Bool
  /-- tač. g: employed in an institution of tač. f -/
  zaposlenUInstituciji : Bool
  /-- tač. g: 'imenovana u komisije ili radna tijela' of an institution of tač. f -/
  uKomisiji : Bool
  /-- tač. g: yearly fees for it of at least two average wages in the Federation -/
  naknadaDvijePlate : Bool
  deriving DecidableEq, Repr

/-- How čl. 1 st. 1 and čl. 4 tač. n stand to each other. -/
inductive Reading where
  /-- each a full definition (the finding's reading) -/
  | bothFull
  /-- čl. 1 is only a short name; čl. 4 tač. n says who is meant -/
  | glossaryDecides
  /-- čl. 4 tač. n names the main cases and shuts nobody of čl. 1 out -/
  | scopeDecides
  deriving DecidableEq, Repr

def izrazi : String := "Izrazi korišteni u ovom Zakonu imaju slijedeće značenje:"

def defA : Definition Term Lice :=
  { term := .izabrani, source := usk "čl. 4 tač. a", scope := izrazi,
    quote := "„izabranim dužnosnicima“ smatraju se zastupnici u Skupštini Unsko - sanskog Kantona (u daljem tekstu: Skupština), vijećnici u gradskim vijećima gradova i općinskim vijećima općina",
    meaning := fun _ x => x.zastupnikIliVijecnik }

def defB : Definition Term Lice :=
  { term := .izvrsni, source := usk "čl. 4 tač. b", scope := izrazi,
    quote := "kao i druga lica, koja su izabrana i imenovana ili je za njihov izbor ili imenovanje data saglasnost od strane zakonodavnog organa Kantona ili gradskih/ općinskih vijeća, Vlade Kantona (u daljnjem tekstu: Vlada), gradonačelnika ili općinskog načelnika",
    meaning := fun _ x => x.izvrsnaFunkcija || x.imenovanOdVlasti }

def defC : Definition Term Lice :=
  { term := .savjetnik, source := usk "čl. 4 tač. c", scope := izrazi,
    quote := "„savjetnicima“ se smatraju savjetnici izabranih dužnosnika i nosilaca izvršnih funkcija koji se imenuju po lex specialis propisima",
    meaning := fun _ x => x.imenovanSavjetnik }

def defD : Definition Term Lice :=
  { term := .ostaliNosilac, source := usk "čl. 4 tač. d", scope := izrazi,
    quote := "“ostalim nosiocima javnih funkcija” smatraju se kantonalni pravobranilac, gradski /općinski pravobranilac i zamjenici pravobranioca, direktor Uprave policije USK, načelnici sektora Uprave policije USK i načelnici policijskih uprava",
    meaning := fun _ x => x.pravobranilacIliPolicija }

def defG : Definition Term Lice :=
  { term := .ostaloImenovano, source := usk "čl. 4 tač. g", scope := izrazi,
    quote := "„ostalim imenovanim licima“ smatraju se lica zaposlena u institucijama iz tačke f) ovog člana imenovana u komisije ili radna tijela i koja ostvaruju godišnju naknadu za rad u tim tijelima u visini najmanje dvije prosječne plate u Federaciji BiH",
    meaning := fun _ x => x.zaposlenUInstituciji && x.uKomisiji && x.naknadaDvijePlate }

/-- The persons čl. 1 st. 1 lists before the brackets. -/
def popis1 (m : Term → Lice → Bool) (x : Lice) : Bool :=
  m .izabrani x || x.imenovaniDuznosnik || m .izvrsni x || m .savjetnik x || m .ostaliNosilac x || m .ostaloImenovano x

/-- The persons of čl. 4 tač. a to d. -/
def popisN (m : Term → Lice → Bool) (x : Lice) : Bool :=
  m .izabrani x || m .izvrsni x || m .savjetnik x || m .ostaliNosilac x

/-- čl. 1 st. 1 (quoted above), on reading `r`. -/
def def1 (r : Reading) : Definition Term Lice :=
  { term := .nosilac, source := usk "čl. 1 st. 1", scope := "u daljem tekstu",
    quote := "izabranih i imenovanih dužnosnika, nosioca izvršnih funkcija, savjetnika, ostalih nosioca javnih funkcija i ostalih imenovanih lica (u daljem tekstu: nosioci javnih funkcija)",
    meaning := fun m x => match r with
      | .glossaryDecides => m .nosilac x
      | _ => popis1 m x }

/-- čl. 4 tač. n (quoted above), on reading `r`. -/
def defN (r : Reading) : Definition Term Lice :=
  { term := .nosilac, source := usk "čl. 4 tač. n", scope := "u smislu ovog zakona",
    quote := "„nosiocima javnih funkcija“ u smislu ovog zakona smatraju se lica iz tačke a) do d) ovog člana.",
    meaning := fun m x => match r with
      | .scopeDecides => m .nosilac x
      | _ => popisN m x }

def nosioci (r : Reading) : DefinitionSet Term Lice :=
  { defs := [defA, defB, defC, defD, defG, def1 r, defN r],
    defined := by
      intro t
      cases t
      · exact ⟨defA, by simp, rfl⟩
      · exact ⟨defB, by simp, rfl⟩
      · exact ⟨defC, by simp, rfl⟩
      · exact ⟨defD, by simp, rfl⟩
      · exact ⟨defG, by simp, rfl⟩
      · exact ⟨def1 r, by simp, rfl⟩
    readings := [
      { words := "(u daljem tekstu: nosioci javnih funkcija); u smislu ovog zakona smatraju se lica iz tačke a) do d) ovog člana",
        source := usk "čl. 1 st. 1; čl. 4 tač. n",
        taken := match r with
          | .bothFull => "two full definitions of one term for the whole act"
          | .glossaryDecides => "čl. 1 only a short name, čl. 4 tač. n the definition"
          | .scopeDecides => "čl. 1 the definition, čl. 4 tač. n its main cases",
        why := "both speak for the rest of the act and neither refers to the other; law 20/24 added the 'ostala imenovana lica' to čl. 1 and as tač. g, and left 'tačke a) do d)' in tač. n" },
      { words := "druga lica, koja su izabrana i imenovana",
        source := usk "čl. 4 tač. b",
        taken := "the appointment, or the consent to it, comes from the bodies named after these words",
        why := "'od strane' goes with all three verbs; were it otherwise, tač. b would take in every appointed person and tač. g would be idle" },
      { words := "Zakon se odnosi i na vršioce dužnosti svih funkcija",
        source := usk "čl. 1 st. 2",
        taken := "acting holders of an office count as its holders, in both definitions alike",
        why := "the witness is no acting holder, so nothing depends on it" }] }

/-- A lawyer employed in a cantonal public institution. Its director appointed her to several commissions, and their yearly fees exceed two average wages. She holds none of the offices of čl. 4 tač. a to d, and no body named in tač. b
appointed her or consented. -/
def clanKomisije : Lice :=
  { zastupnikIliVijecnik := false, izvrsnaFunkcija := false, imenovanOdVlasti := false, imenovanSavjetnik := false,
    pravobranilacIliPolicija := false, imenovaniDuznosnik := false, zaposlenUInstituciji := true, uKomisiji := true, naknadaDvijePlate := true }

/-- **The defect.** On the reading `bothFull` the employee is a holder of public office by čl. 1 st. 1 and not by čl. 4 tač. n, so no meaning of the term satisfies both. -/
theorem defect : DefinitionUnsatisfiable (nosioci .bothFull) := by
  apply unsatisfiable_of
  intro m hm
  have a := congrFun (hm defA (by simp [nosioci])) clanKomisije
  have b := congrFun (hm defB (by simp [nosioci])) clanKomisije
  have c := congrFun (hm defC (by simp [nosioci])) clanKomisije
  have d := congrFun (hm defD (by simp [nosioci])) clanKomisije
  have g := congrFun (hm defG (by simp [nosioci])) clanKomisije
  have h1 := congrFun (hm (def1 .bothFull) (by simp [nosioci])) clanKomisije
  have hn := congrFun (hm (defN .bothFull) (by simp [nosioci])) clanKomisije
  simp only [defA, defB, defC, defD, defG, def1, defN, popis1, popisN, clanKomisije] at a b c d g h1 hn
  rw [a, b, c, d] at hn
  rw [a, b, c, d, g] at h1
  rw [h1] at hn
  exact absurd hn (by decide)

/-! ## The other readings -/

/-- The meanings of the other terms, which no reading changes. -/
def base : Term → Lice → Bool
  | .izabrani => fun x => x.zastupnikIliVijecnik
  | .izvrsni => fun x => x.izvrsnaFunkcija || x.imenovanOdVlasti
  | .savjetnik => fun x => x.imenovanSavjetnik
  | .ostaliNosilac => fun x => x.pravobranilacIliPolicija
  | .ostaloImenovano => fun x => x.zaposlenUInstituciji && x.uKomisiji && x.naknadaDvijePlate
  | .nosilac => fun _ => false

def narrow : Term → Lice → Bool
  | .nosilac => popisN base
  | t => base t

def wide : Term → Lice → Bool
  | .nosilac => popis1 base
  | t => base t

/-- If čl. 4 tač. n decides, the definitions have a meaning, and she is no holder of public office … -/
theorem glossary_satisfiable : ¬ DefinitionUnsatisfiable (nosioci .glossaryDecides) :=
  not_unsatisfiable_of_satisfied (m := narrow) (by
    intro d hd
    simp only [nosioci, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rfl)

theorem narrow_leaves_her_out : narrow .nosilac clanKomisije = false := by decide

/-- … if čl. 1 decides, they have one too, and she is. -/
theorem scope_satisfiable : ¬ DefinitionUnsatisfiable (nosioci .scopeDecides) :=
  not_unsatisfiable_of_satisfied (m := wide) (by
    intro d hd
    simp only [nosioci, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rfl)

theorem wide_takes_her_in : wide .nosilac clanKomisije = true := by decide

end BihLaw.Findings.Bih4015
