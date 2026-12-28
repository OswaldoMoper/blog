{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import qualified Data.ByteString    as BS
import           Data.Foldable      (for_)
import           Data.List          (isPrefixOf)
import           Data.Text          (Text)
import qualified Data.Text          as T
import           Data.Text.Encoding (decodeUtf8)
import           System.Directory   (createDirectoryIfMissing)
import           System.Environment (getEnvironment)
import           System.Exit        (ExitCode (..))
import           System.FilePath    (takeDirectory, (</>))
import           System.IO.Temp     (withSystemTempDirectory)
import           System.Process     (CreateProcess (env), proc,
                                     readCreateProcessWithExitCode)
import           Test.Hspec

import           Content

main :: IO ()
main = hspec $ do
  describe "parseDoc" $ do
    it "takes every field from the file name when there is no front matter" $ do
      let input = "# Heading\n\nText\n"
      withDoc "7-Field_notes-draft.md" input $ \(Doc meta body) -> do
        dmTitle meta `shouldBe` "Field Notes Draft"
        dmNavLabel meta `shouldBe` "Field Notes Draft"
        dmSlug meta `shouldBe` "field_notes-draft"
        dmDescription meta `shouldBe` defaultDescription
        dmInNav meta `shouldBe` True
        dmOrder meta `shouldBe` Just 7
        body `shouldBe` input

    it "takes a full front matter over the file name, except for the menu label" $ do
      let input = T.unlines
            [ "---"
            , "title: A title"
            , "description: A description"
            , "slug: elsewhere"
            , "inNav: false"
            , "---"
            , "Body"
            ]
      withDoc "3-file-name.md" input $ \(Doc meta body) -> do
        dmTitle meta `shouldBe` "A title"
        dmDescription meta `shouldBe` "A description"
        dmSlug meta `shouldBe` "elsewhere"
        dmNavLabel meta `shouldBe` "File Name"
        dmInNav meta `shouldBe` False
        dmOrder meta `shouldBe` Just 3
        body `shouldBe` "Body\n"

    it "rejects a front matter that is never closed" $
      errorOf (parseDoc "page.md" "---\ntitle: A title\n\nBody\n")
        `shouldBe` Just "front-matter: missing closing '---'"

    it "rejects a front matter that is not valid YAML" $
      errorOf (parseDoc "page.md" "---\ntitle: [unclosed\n---\nBody\n")
        `shouldSatisfy` maybe False ("front-matter YAML error: " `isPrefixOf`)

    it "derives a missing slug from the file name, not from the title" $
      withDoc "2-File-Name.md" "---\ntitle: Another title\n---\nBody\n" $ \doc ->
        dmSlug (docMeta doc) `shouldBe` "file-name"

    it "keeps a page with inNav: false out of the menu" $
      withDoc "page.md" "---\ninNav: false\n---\nBody\n" $ \doc ->
        dmInNav (docMeta doc) `shouldBe` False

    it "reads the prefixes 9- and 11- as numbers" $
      withDoc "9-page.md" "Body\n" $ \nine ->
        withDoc "11-page.md" "Body\n" $ \eleven ->
          (dmOrder (docMeta nine), dmOrder (docMeta eleven))
            `shouldBe` (Just 9, Just 11)

  describe "generated site" $ beforeAll (generateHome numberedAndNot) $ do
    it "orders the menu as Home, numbered pages by number, other pages, external links" $ \home ->
      menu home `shouldBe`
        [ "/\">Home"
        , "/zulu/\">Zulu"
        , "/alpha/\">Alpha"
        , "/bravo/\">Bravo"
        , "https://nixtalk.oswaldomoper.com\">NixTalk"
        , "https://dashboardf1.oswaldomoper.com\">DashboardF1"
        ]

    it "renders the DashboardF1 link hidden, with the URL it is probed at" $ \home ->
      T.unpack home `shouldContain`
        "<li class=\"hidden\" data-probe=\"https://dashboardf1.oswaldomoper.com/api/site\">\
        \<a href=\"https://dashboardf1.oswaldomoper.com\">DashboardF1</a></li>"

  describe "pages without a number" $
    it "are ordered by label, ignoring case, however the files were created" $ do
      let names = ["about.md", "cactus.md", "CV.md", "delta.md"]
      for_ [names, reverse names] $ \created -> do
        home <- generateHome [(name, "Body\n") | name <- created]
        menu home `shouldBe`
          [ "/\">Home"
          , "/about/\">About"
          , "/cactus/\">Cactus"
          , "/cv/\">CV"
          , "/delta/\">Delta"
          , "https://nixtalk.oswaldomoper.com\">NixTalk"
          , "https://dashboardf1.oswaldomoper.com\">DashboardF1"
          ]

numberedAndNot :: [(FilePath, String)]
numberedAndNot =
  [ ("11-alpha.md", "Body\n")
  , ("9-zulu.md", "Body\n")
  , ("bravo.md", "Body\n")
  , ("1-hidden.md", "---\ninNav: false\n---\nBody\n")
  ]

withDoc :: FilePath -> Text -> (Doc -> Expectation) -> Expectation
withDoc path input check = either expectationFailure check (parseDoc path input)

errorOf :: Either String Doc -> Maybe String
errorOf = either Just (const Nothing)

-- | Run @static-gen@ over the given content pages, created in list order, and
-- return the home page it writes.
generateHome :: [(FilePath, String)] -> IO Text
generateHome pages = withSystemTempDirectory "generator-test" $ \tmp -> do
  let dataDir = tmp </> "data"
      outDir  = tmp </> "site"
      write path body = do
        createDirectoryIfMissing True (takeDirectory (dataDir </> path))
        writeFile (dataDir </> path) body
  mapM_ (\path -> write path "") $
    [ "static/css/bootstrap.css"
    , "static/css/default-layout.css"
    , "static/css/homepage.css"
    , "config/robots.txt"
    , "config/favicon.ico"
    ]
  mapM_ (\(name, body) -> write ("content/pages" </> name) body) pages
  inherited <- getEnvironment
  let overrides = [("blog_datadir", dataDir), ("SITE_OUT", outDir)]
      command = (proc "static-gen" [])
        { env = Just (overrides ++ filter ((`notElem` map fst overrides) . fst) inherited) }
  (code, _, err) <- readCreateProcessWithExitCode command ""
  (code, err) `shouldBe` (ExitSuccess, "")
  decodeUtf8 <$> BS.readFile (outDir </> "index.html")

-- | The navbar links of a page, in order, each as @href">label@.
menu :: Text -> [Text]
menu page =
  map (fst . T.breakOn "</a>") (drop 1 (T.splitOn "<a href=\"" list))
  where
    list = fst (T.breakOn "</ul>" (snd (T.breakOn "class=\"nav navbar-nav\"" page)))
