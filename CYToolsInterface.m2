newPackage(
    "CYToolsInterface",
    Version => "0.1",
    Date => "28 December 2026",
    Headline => "an interface to CYTools, for comparing and testing Macaulay2 code",
    Authors => {
        {Name => "Mike Stillman",
            Email => "mikestillman1@gmail.com",
            HomePage => "https://mikestillman.github.io"}
        },
    Keywords => {"Interfaces", "Toric Geometry"},
    HomePage => "https://github.com/mikestillman/stringtorics",
    AuxiliaryFiles => false,
    DebuggingMode => false,
    -- "python": the Python executable of an environment in which CYTools is installed.
    -- "" means: search for one (see cytoolsPython).  Set it in the file
    -- init-CYToolsInterface.m2 in the application directory, or with setCYToolsPython.
    Configuration => {"python" => ""},
    PackageImports => {"JSON", "Triangulations"}
    )

export {
    -- locating CYTools
    "cytoolsPython",
    "setCYToolsPython",
    "cytoolsAvailable",
    -- CYTools functions
    "cytoolsTwoFaceInequivalentFRSTs",
    -- option names
    "Python"
    }

------------------------------------------------------------------------
-- Locating CYTools
--
-- CYTools is a Python package, usually installed in a conda environment.
-- We need the python executable of that environment.  It is, in order:
--   1. the Python option of the function called (if not null),
--   2. the one set by setCYToolsPython,
--   3. the "python" entry of the package configuration (if not ""),
--   4. the first of pythonCandidates() that can import cytools.
-- The result of the search (4) is cached.
------------------------------------------------------------------------

-- conda installations, and environment names, that the search looks at
condaBases = {"~/miniforge3", "~/mambaforge", "~/miniconda3",
    "~/anaconda3", "/opt/homebrew/Caskroom/miniforge/base"}
condaEnvNames = {"cytools", "cytools-dev"}

-- Python executables to try, in order
pythonCandidates = () -> (
    L := flatten for b in condaBases list for e in condaEnvNames list b | "/envs/" | e | "/bin/python";
    L = apply(L, f -> replace("^~", getenv "HOME", f));
    append(select(L, fileExists), "python3"))

-- the path in single quotes, for a shell command
shellQuote = s -> "'" | replace("'", "'\\\\''", s) | "'"

-- true if this python can import cytools
canImportCYTools = method()
canImportCYTools String := Boolean => py -> (
    0 == run(shellQuote py | " -I -c 'import cytools' >/dev/null 2>&1"))

cytoolsState = new MutableHashTable -- keys: "set" (from setCYToolsPython), "found" (search result)

findCYToolsPython = () -> (
    if cytoolsState#?"found" then return cytoolsState#"found";
    py := select(1, pythonCandidates(), canImportCYTools);
    cytoolsState#"found" = if #py == 0 then null else first py)

-- the python to use, or null if there is none; opt is the value of a Python option
cytoolsPythonOrNull = opt -> (
    if opt =!= null then opt
    else if cytoolsState#?"set" then cytoolsState#"set"
    else (
        c := (options CYToolsInterface).Configuration#"python";
        if c =!= "" then c else findCYToolsPython()))

cytoolsPython = () -> (
    py := cytoolsPythonOrNull null;
    if py === null then error(
        "cannot find a Python with CYTools installed; tried" | newline |
        concatenate between(newline, apply(pythonCandidates(), f -> "  " | f)) | newline |
        "Use setCYToolsPython, or set \"python\" in init-CYToolsInterface.m2 in the application directory." | newline |
        "CYTools is at https://cy.tools");
    py)

setCYToolsPython = method(TypicalValue => String)
setCYToolsPython String := String => py -> (
    py = replace("^~", getenv "HOME", py);
    if not canImportCYTools py then error("cannot import cytools with ", py);
    cytoolsState#"set" = py)

cytoolsAvailable = () -> (
    py := cytoolsPythonOrNull null;
    py =!= null and canImportCYTools py)

------------------------------------------------------------------------
-- Running CYTools
--
-- runCYTools(py, script, input): runs the Python code `script` with `py`.
-- The script reads its input, a JSON object, from the file named by sys.argv[1],
-- and writes its answer, also JSON, to the file named by sys.argv[2].
-- Returns the answer, as a Macaulay2 value (via fromJSON).  If Python fails,
-- the error message is its standard error.
------------------------------------------------------------------------

runCYTools = method()
runCYTools(String, String, HashTable) := (py, script, input) -> (
    base := temporaryFileName();
    scriptFile := base | ".py";
    inFile := base | "-in.json";
    outFile := base | "-out.json";
    errFile := base | "-err.txt";
    scriptFile << script << close;
    inFile << toJSON input << close;
    cmd := shellQuote py | " -I " | scriptFile | " " | inFile | " " | outFile | " 2> " | errFile;
    if debugLevel > 0 then printerr cmd;
    ret := run cmd;
    if ret != 0 then error("CYTools (" | py | ") failed:" | newline | get errFile);
    answer := fromJSON get outFile;
    scan({scriptFile, inFile, outFile, errFile}, f -> if fileExists f then removeFile f);
    answer)

------------------------------------------------------------------------
-- cytoolsTwoFaceInequivalentFRSTs
------------------------------------------------------------------------

-- Input: {"vertices": list of points}.  Output: {"points": the nonzero points used, in
-- CYTools' order; "fans": for each FRST, its simplices without the origin (CYTools' point 0),
-- as 0-based indices into "points"; "seconds": the time of ntfe_frsts alone}.
ntfeScript = ///
import json, sys, time
from cytools import Polytope
inp = json.load(open(sys.argv[1]))
p = Polytope(inp["vertices"])
if not p.is_reflexive():
    sys.exit("the polytope is not reflexive")
pts = p.points()
if any(pts[0]):
    sys.exit("CYTools' first point is not the origin")
t0 = time.perf_counter()
ts = p.ntfe_frsts()
secs = time.perf_counter() - t0
fans = []
for t in ts:
    if not (t.points() == pts).all():
        sys.exit("a triangulation is on other points than the polytope")
    cones = []
    for s in t.simplices():
        s = [int(j) for j in s]
        if 0 not in s:
            sys.exit("a triangulation is not star with respect to the origin")
        cones.append(sorted(j - 1 for j in s if j != 0))
    fans.append(sorted(cones))
json.dump({"points": [[int(x) for x in q] for q in pts[1:]], "fans": fans, "seconds": secs},
          open(sys.argv[2], "w"))
///

cytoolsTwoFaceInequivalentFRSTs = method(Options => {Python => null})
cytoolsTwoFaceInequivalentFRSTs Matrix := List => opts -> V -> (
    if ring V =!= ZZ then error "cytoolsTwoFaceInequivalentFRSTs: expected a matrix over ZZ";
    if numRows V != 4 then error "cytoolsTwoFaceInequivalentFRSTs: expected the vertices of a 4-dimensional polytope";
    py := if opts.Python =!= null then opts.Python else cytoolsPython();
    answer := runCYTools(py, ntfeScript, hashTable {"vertices" => entries transpose V});
    if debugLevel > 0 then printerr("cytoolsTwoFaceInequivalentFRSTs: CYTools ntfe_frsts took " | toString answer#"seconds" | " s");
    A := transpose matrix answer#"points";
    apply(answer#"fans", F -> triangulation(A, F)))

------------------------------------------------------------------------
-- Documentation
------------------------------------------------------------------------

beginDocumentation()

doc ///
  Key
    CYToolsInterface
  Headline
    an interface to CYTools, for comparing and testing Macaulay2 code
  Description
    Text
      @HREF{"https://cy.tools", "CYTools"}@ is a Python package for Calabi-Yau
      hypersurfaces in toric varieties, by McAllister, Moritz, Nally, Taylor, MacFadden and others.
      This package interfaces to some of the functionality of cytools and is used in the package 
      @TO "StringTorics::StringTorics"@.

      CYTools is not installed with Macaulay2.  It is usually installed in a conda environment,
      and this package needs that environment's Python executable;
      see @TO cytoolsPython@ for how it is found.  See @HREF{"https://cy.tools", "CYTools"}@
      for up-to-date installation instructions.  This installation is fairly easy on linux and
      on MacOS.
    Example
      cytoolsAvailable()
    Text
      The functions so far:

      @UL {
          {TO cytoolsTwoFaceInequivalentFRSTs, " -- the 2-face inequivalent fine regular star triangulations of a reflexive polytope"},
          {TO cytoolsPython, " -- the Python executable used"},
          {TO setCYToolsPython, " -- choose the Python executable"},
          {TO cytoolsAvailable, " -- whether CYTools can be used"}
          }@
  Caveat
    Each call starts a new Python process, which imports CYTools (about half a second).
    Data is passed in JSON files.
///

doc ///
  Key
    cytoolsPython
  Headline
    the Python executable used to run CYTools
  Usage
    cytoolsPython()
  Outputs
    :String
      the path of a Python executable that can import {\tt cytools}
  Description
    Text
      The Python executable is, in order:
      the {\tt Python} option of the function called, if given;
      the one set by @TO setCYToolsPython@;
      the {\tt "python"} entry of the package's configuration, if it is not empty
      (it can be set in the file {\tt init-CYToolsInterface.m2} in the
      @TO applicationDirectory@);
      and otherwise the first that can import {\tt cytools} of
      {\tt <base>/envs/<env>/bin/python}, for {\tt <base>} one of
      {\tt ~/miniforge3}, {\tt ~/mambaforge}, {\tt ~/miniconda3}, {\tt ~/anaconda3},
      {\tt /opt/homebrew/Caskroom/miniforge/base},
      and {\tt <env>} one of {\tt cytools}, {\tt cytools-dev},
      and finally {\tt python3} on the path.
      The result of this search is remembered for the rest of the session.
    Example
      cytoolsPython()
  Caveat
    An error is raised if no Python executable with CYTools is found.
    Use @TO cytoolsAvailable@ to test that without an error.
  SeeAlso
    setCYToolsPython
    cytoolsAvailable
///

doc ///
  Key
    setCYToolsPython
    (setCYToolsPython, String)
  Headline
    choose the Python executable used to run CYTools
  Usage
    setCYToolsPython py
  Inputs
    py:String
      the path of a Python executable, for example that of a conda environment,
      {\tt "~/miniforge3/envs/cytools/bin/python"}
  Outputs
    :String
      the path, with a leading {\tt ~} replaced by the home directory
  Description
    Text
      From now on in this session, CYTools is run with {\tt py}, unless a function is given
      the option {\tt Python}.  An error is raised if {\tt py} cannot import {\tt cytools}.
    Example
      setCYToolsPython cytoolsPython()
  SeeAlso
    cytoolsPython
///

doc ///
  Key
    cytoolsAvailable
  Headline
    whether CYTools can be used
  Usage
    cytoolsAvailable()
  Outputs
    :Boolean
      whether the Python executable given by @TO cytoolsPython@ exists and can import {\tt cytools}
  Description
    Example
      cytoolsAvailable()
  SeeAlso
    cytoolsPython
///

doc ///
  Key
    cytoolsTwoFaceInequivalentFRSTs
    (cytoolsTwoFaceInequivalentFRSTs, Matrix)
    [cytoolsTwoFaceInequivalentFRSTs, Python]
    Python
  Headline
    the 2-face inequivalent FRSTs of a reflexive polytope, computed by CYTools
  Usage
    cytoolsTwoFaceInequivalentFRSTs V
  Inputs
    V:Matrix
      over $\ZZ$, with 4 rows, whose columns are the vertices of a reflexive polytope $P$
    Python => String
      the Python executable to use; if @TO null@ (the default), the one given by @TO cytoolsPython@
  Outputs
    :List
      of @TO "Triangulations::Triangulation"@ objects, one for each class of fine regular
      star triangulations of $P$ that are inequivalent on the 2-faces of $P$ (NTFE classes),
      in the order CYTools gives them
  Description
    Text
      This calls the CYTools method {\tt Polytope.ntfe\_frsts}, which implements the algorithm of
      MacFadden, @HREF{"https://arxiv.org/abs/2309.10855", "arXiv:2309.10855"}@.
      Two fine regular star triangulations are 2-face equivalent if they restrict to the same
      triangulation of every 2-face of $P$; by Wall's theorem, the Calabi-Yau threefolds they define
      are then diffeomorphic.

      Each triangulation is returned as a fan: its cones are those of the FRST with the origin
      removed.  All of them are on the same matrix $A$, whose columns are the nonzero lattice points
      of $P$ that CYTools uses (by default, those not interior to facets), in CYTools' order.
    Text
      Here is the polytope of a test of @TO "StringTorics::StringTorics"@: the polar of the
      Kreuzer-Skarke polytope with $h^{1,1} = h^{2,1} = 15$ and id 8.
    Example
      V = transpose matrix {{-1,0,0,-1}, {0,1,0,-1}, {-1,0,-1,-1}, {-1,1,-1,-1}, {1,-1,1,-1},
                            {-1,1,1,-1}, {2,-1,2,-1}, {-1,0,-1,1}, {1,-1,-1,3}}
      Ts = cytoolsTwoFaceInequivalentFRSTs V;
      #Ts
      assert(#Ts == 231)
      A = matrix first Ts
      #max first Ts
  Caveat
    Only 4-dimensional polytopes (Calabi-Yau threefolds) are allowed for now.
    For 2-faces with more than 17 lattice points, CYTools samples their FRTs rather than listing
    all of them, so the answer might then be incomplete.
    No options of {\tt ntfe\_frsts} (sampling, seeds, parallelism) are passed yet.
  SeeAlso
    cytoolsPython
    "StringTorics::findTwoFaceInequivalentFRSTs"
///

------------------------------------------------------------------------
-- Tests
-- They need CYTools; without it they pass without testing anything.
------------------------------------------------------------------------

TEST ///
  -- the simplex of P^4: one FRST
  if cytoolsAvailable() then (
      V = transpose matrix {{1,0,0,0}, {0,1,0,0}, {0,0,1,0}, {0,0,0,1}, {-1,-1,-1,-1}};
      Ts = cytoolsTwoFaceInequivalentFRSTs V;
      assert(#Ts == 1);
      T = first Ts;
      assert(numColumns matrix T == 5);
      assert(#max T == 5);
      assert(sort apply(max T, sort) == subsets(5, 4)))
///

TEST ///
  -- StringTorics test #22's polytope: 231 classes (as StringTorics' findTwoFaceInequivalentFRSTs)
  if cytoolsAvailable() then (
      V = transpose matrix {{-1,0,0,-1}, {0,1,0,-1}, {-1,0,-1,-1}, {-1,1,-1,-1}, {1,-1,1,-1},
                            {-1,1,1,-1}, {2,-1,2,-1}, {-1,0,-1,1}, {1,-1,-1,3}};
      Ts = cytoolsTwoFaceInequivalentFRSTs V;
      assert(#Ts == 231);
      A = matrix first Ts;
      assert(numColumns A == 17);
      assert all(Ts, T -> matrix T === A);
      assert(#unique apply(Ts, T -> sort max T) == 231))
///

TEST ///
  -- errors
  if cytoolsAvailable() then (
      assert(try (cytoolsTwoFaceInequivalentFRSTs matrix {{1,0},{0,1}}; false) else true);
      assert(try (cytoolsTwoFaceInequivalentFRSTs(matrix {{1,0,0,0},{0,1,0,0},{0,0,1,0},{0,0,0,1}} ** QQ); false) else true);
      -- not reflexive: twice the simplex of P^4
      V = 2 * transpose matrix {{1,0,0,0}, {0,1,0,0}, {0,0,1,0}, {0,0,0,1}, {-1,-1,-1,-1}};
      assert(try (cytoolsTwoFaceInequivalentFRSTs V; false) else true));
  assert(try (setCYToolsPython "/nonexistent/python"; false) else true)
///

end--

restart
needsPackage("CYToolsInterface", FileName => "~/src/stringtorics/CYToolsInterface.m2")
check "CYToolsInterface"
installPackage("CYToolsInterface", FileName => "~/src/stringtorics/CYToolsInterface.m2")
