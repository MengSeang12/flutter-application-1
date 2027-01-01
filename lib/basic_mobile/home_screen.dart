import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final String _pic1 =
      "https://tse1.mm.bing.net/th/id/OIP.tQCf-OUsmdJwWqIKO06xogHaEK?r=0&rs=1&pid=ImgDetMain&o=7&rm=3";
  final String _pic2 =
      "https://tse3.mm.bing.net/th/id/OIP.qUL8Uf2PhS8QKQb-NyIpaAAAAA?r=0&w=425&h=325&rs=1&pid=ImgDetMain&o=7&rm=3";

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _buildBody(),
      drawer: _buildDrawer(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.green.shade900),
            child: Center(
              child: CircleAvatar(
                radius: 40,
                backgroundImage: CachedNetworkImageProvider(
                  'https://scontent-sin11-1.xx.fbcdn.net/v/t39.30808-6/485802602_1703459956876822_5166286258312026533_n.jpg?stp=dst-jpg_tt6&cstp=mx1080x1080&ctp=s1080x1080&_nc_cat=104&ccb=1-7&_nc_sid=a5f93a&_nc_eui2=AeG4Rctl2ah_wSVC7YHRXr29HhUwB1izBJceFTAHWLMEl4pBlGQBTKPEwjAfGy0K1VZhNQa-ZWoccxvP0surkY7H&_nc_ohc=o2LOubwfR_0Q7kNvwHSIPJm&_nc_oc=AdoOtfFXnH4irpRy_sJcBLUJoEj50AcpShGeGssU5SkS09ST5nNFZQS-GEQvaSBeCSW3yshV2GEyvjqsGI5a2cUr&_nc_zt=23&_nc_ht=scontent-sin11-1.xx&_nc_gid=AfzfmRfcx48ufz-rpgE-_g&_nc_ss=7b2a8&oh=00_AQNNdXYTNf_wmpklfEUqBKFMW6FYA88wMGI1oZrDn-9c8A&oe=6AE2A022',
                ),
              ),
            ),
          ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.house, size: 20),
            title: Text("Home", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            trailing: const Icon(Icons.navigate_next),
            onTap: () {},
          ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.phone, size: 20),
            title: Text("Contact", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            trailing: const Icon(Icons.navigate_next),
            onTap: () {},
          ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.locationPin, size: 20),
            title: Text("Location", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            trailing: const Icon(Icons.navigate_next),
            onTap: () {},
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ClipOval(
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: CachedNetworkImage(
                    imageUrl: _pic2,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => const Icon(Icons.error),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                "version 1.0.0",
                style: GoogleFonts.roboto(color: Colors.grey, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          alignment: Alignment.centerRight,
          children: [
            _buildRoundedImage(_pic1),
            Positioned(
              right: 12,
              child: IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_right,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundedImage(String image) { 
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: CachedNetworkImage(
        imageUrl: image,
        // Fixed: provided explicit underscores for unused parameters
        placeholder: (_, __) => Container(color: Colors.grey.shade900),
        errorWidget: (_, __, ___) => Container(
          color: Colors.grey,
          alignment: Alignment.center,
          child: const Icon(Icons.error),
        ), 
        color: const Color.fromARGB(255, 160, 76, 27),
        colorBlendMode: BlendMode.screen,
      ), 
    ); 
  }

  AppBar _buildAppBar() {
    return AppBar(
      centerTitle: true,
      backgroundColor: Colors.green.shade900,
      foregroundColor: Colors.white,
      leading: IconButton(
        onPressed: () {
          _scaffoldKey.currentState!.openDrawer();
        },
        icon: const FaIcon(FontAwesomeIcons.stop, size: 20),
      ),
      title: Text(
        "កម្មវិធីខ្មែរ",
        style: GoogleFonts.notoSansKhmer(
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const FaIcon(FontAwesomeIcons.twitch, size: 18),
        ),
        IconButton(
          onPressed: () {},
          icon: const FaIcon(FontAwesomeIcons.share, size: 18),
        ),
      ],
    );
  }
}