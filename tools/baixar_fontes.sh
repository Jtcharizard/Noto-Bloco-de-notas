#!/bin/bash
# Baixa as fontes do app e, com --leve, deixa cada uma bem menor:
# fixa o peso normal (fontes variáveis) e mantém só as letras usadas em português.
set -e
mkdir -p assets/fonts
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/poppins/Poppins-Regular.ttf -o assets/fonts/Poppins-Regular.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/poppins/Poppins-Bold.ttf -o assets/fonts/Poppins-Bold.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/montserrat/Montserrat%5Bwght%5D.ttf' -o assets/fonts/Montserrat.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/playfairdisplay/PlayfairDisplay%5Bwght%5D.ttf' -o assets/fonts/PlayfairDisplay.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/bebasneue/BebasNeue-Regular.ttf -o assets/fonts/BebasNeue-Regular.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/lobster/Lobster-Regular.ttf -o assets/fonts/Lobster-Regular.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/pacifico/Pacifico-Regular.ttf -o assets/fonts/Pacifico-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/caveat/Caveat%5Bwght%5D.ttf' -o assets/fonts/Caveat.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/dancingscript/DancingScript%5Bwght%5D.ttf' -o assets/fonts/DancingScript.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/oswald/Oswald%5Bwght%5D.ttf' -o assets/fonts/Oswald.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/raleway/Raleway%5Bwght%5D.ttf' -o assets/fonts/Raleway.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/lora/Lora%5Bwght%5D.ttf' -o assets/fonts/Lora.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/nunito/Nunito%5Bwght%5D.ttf' -o assets/fonts/Nunito.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/quicksand/Quicksand%5Bwght%5D.ttf' -o assets/fonts/Quicksand.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/rubik/Rubik%5Bwght%5D.ttf' -o assets/fonts/Rubik.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/cinzel/Cinzel%5Bwght%5D.ttf' -o assets/fonts/Cinzel.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/bangers/Bangers-Regular.ttf -o assets/fonts/Bangers-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/comfortaa/Comfortaa%5Bwght%5D.ttf' -o assets/fonts/Comfortaa.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/inter/Inter%5Bopsz,wght%5D.ttf' -o assets/fonts/Inter.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/firasans/FiraSans-Regular.ttf -o assets/fonts/FiraSans-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/firacode/FiraCode%5Bwght%5D.ttf' -o assets/fonts/FiraCode.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/josefinsans/JosefinSans%5Bwght%5D.ttf' -o assets/fonts/JosefinSans.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/abrilfatface/AbrilFatface-Regular.ttf -o assets/fonts/AbrilFatface-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/fredoka/Fredoka%5Bwdth,wght%5D.ttf' -o assets/fonts/Fredoka.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/kalam/Kalam-Regular.ttf -o assets/fonts/Kalam-Regular.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/apache/satisfy/Satisfy-Regular.ttf -o assets/fonts/Satisfy-Regular.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/righteous/Righteous-Regular.ttf -o assets/fonts/Righteous-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf' -o assets/fonts/SpaceGrotesk.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/manrope/Manrope%5Bwght%5D.ttf' -o assets/fonts/Manrope.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/urbanist/Urbanist%5Bwght%5D.ttf' -o assets/fonts/Urbanist.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/dmserifdisplay/DMSerifDisplay-Regular.ttf -o assets/fonts/DMSerifDisplay-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/librebaskerville/LibreBaskerville%5Bwght%5D.ttf' -o assets/fonts/LibreBaskerville-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/apache/robotoslab/RobotoSlab%5Bwght%5D.ttf' -o assets/fonts/RobotoSlab.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/merriweather/Merriweather%5Bopsz,wdth,wght%5D.ttf' -o assets/fonts/Merriweather.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ufl/ubuntu/Ubuntu-Regular.ttf' -o assets/fonts/Ubuntu.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/ptsans/PT_Sans-Web-Regular.ttf' -o assets/fonts/PTSans.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/inconsolata/Inconsolata%5Bwdth,wght%5D.ttf' -o assets/fonts/Inconsolata.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/dosis/Dosis%5Bwght%5D.ttf' -o assets/fonts/Dosis.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/anton/Anton-Regular.ttf' -o assets/fonts/Anton.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/shadowsintolight/ShadowsIntoLight.ttf' -o assets/fonts/ShadowsIntoLight.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/amaticsc/AmaticSC-Regular.ttf' -o assets/fonts/AmaticSC.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/indieflower/IndieFlower-Regular.ttf' -o assets/fonts/IndieFlower.ttf
# 4.3: mais 15 fontes
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/sora/Sora%5Bwght%5D.ttf' -o assets/fonts/Sora.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/outfit/Outfit%5Bwght%5D.ttf' -o assets/fonts/Outfit.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/lexend/Lexend%5Bwght%5D.ttf' -o assets/fonts/Lexend.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/plusjakartasans/PlusJakartaSans%5Bwght%5D.ttf' -o assets/fonts/PlusJakartaSans.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/lato/Lato-Regular.ttf' -o assets/fonts/Lato.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/opensans/OpenSans%5Bwdth,wght%5D.ttf' -o assets/fonts/OpenSans.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/sourceserif4/SourceSerif4%5Bopsz,wght%5D.ttf' -o assets/fonts/SourceSerif4.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/ebgaramond/EBGaramond%5Bwght%5D.ttf' -o assets/fonts/EBGaramond.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/patrickhand/PatrickHand-Regular.ttf' -o assets/fonts/PatrickHand.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/apache/permanentmarker/PermanentMarker-Regular.ttf' -o assets/fonts/PermanentMarker.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/pressstart2p/PressStart2P-Regular.ttf' -o assets/fonts/PressStart2P.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/orbitron/Orbitron%5Bwght%5D.ttf' -o assets/fonts/Orbitron.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/greatvibes/GreatVibes-Regular.ttf' -o assets/fonts/GreatVibes.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf' -o assets/fonts/JetBrainsMono.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/baloo2/Baloo2%5Bwght%5D.ttf' -o assets/fonts/Baloo2.ttf

# 4.5: mais 20 fontes (4 pixeladas)
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/vt323/VT323-Regular.ttf' -o assets/fonts/VT323.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/silkscreen/Silkscreen-Regular.ttf' -o assets/fonts/Silkscreen.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/pixelifysans/PixelifySans%5Bwght%5D.ttf' -o assets/fonts/PixelifySans.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/jersey10/Jersey10-Regular.ttf' -o assets/fonts/Jersey10.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/bitter/Bitter%5Bwght%5D.ttf' -o assets/fonts/Bitter.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/lilitaone/LilitaOne-Regular.ttf' -o assets/fonts/LilitaOne.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/apache/chewy/Chewy-Regular.ttf' -o assets/fonts/Chewy.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/gloriahallelujah/GloriaHallelujah.ttf' -o assets/fonts/GloriaHallelujah.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/courgette/Courgette-Regular.ttf' -o assets/fonts/Courgette.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/sacramento/Sacramento-Regular.ttf' -o assets/fonts/Sacramento.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/spacemono/SpaceMono-Regular.ttf' -o assets/fonts/SpaceMono.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/archivoblack/ArchivoBlack-Regular.ttf' -o assets/fonts/ArchivoBlack.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/barlow/Barlow-Regular.ttf' -o assets/fonts/Barlow.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/kanit/Kanit-Regular.ttf' -o assets/fonts/Kanit.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/comicneue/ComicNeue-Regular.ttf' -o assets/fonts/ComicNeue.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/apache/specialelite/SpecialElite-Regular.ttf' -o assets/fonts/SpecialElite.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/bungee/Bungee-Regular.ttf' -o assets/fonts/Bungee.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/monoton/Monoton-Regular.ttf' -o assets/fonts/Monoton.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/mulish/Mulish%5Bwght%5D.ttf' -o assets/fonts/Mulish.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/yesevaone/YesevaOne-Regular.ttf' -o assets/fonts/YesevaOne.ttf

# 4.5.2: mais 5 fontes
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/dmsans/DMSans%5Bopsz,wght%5D.ttf' -o assets/fonts/DMSans.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/worksans/WorkSans%5Bwght%5D.ttf' -o assets/fonts/WorkSans.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/creepster/Creepster-Regular.ttf -o assets/fonts/Creepster-Regular.ttf
curl -fL https://raw.githubusercontent.com/google/fonts/main/ofl/zillaslab/ZillaSlab-Regular.ttf -o assets/fonts/ZillaSlab-Regular.ttf
curl -fL 'https://raw.githubusercontent.com/google/fonts/main/ofl/crimsonpro/CrimsonPro%5Bwght%5D.ttf' -o assets/fonts/CrimsonPro.ttf

if [ "$1" = "--leve" ]; then
  pip install --quiet fonttools brotli >/dev/null 2>&1 || pip install --quiet --break-system-packages fonttools
  python3 tools/fontes_leves.py assets/fonts/*.ttf
fi
