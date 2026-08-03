{...}: {
  programs.plasma = {
    input = {
      mice = [
        {
          name = "Razer Razer DeathAdder Essential";
          vendorId = "1532";
          productId = "0098";
          accelerationProfile = "none";
        }
      ];

      touchpads = [
        {
          name = "ELAN0307:00 04F3:3282 Touchpad";
          vendorId = "04F3";
          productId = "3282";
          accelerationProfile = "default";
          tapToClick = true;
          naturalScroll = true;
          disableWhileTyping = true;
        }
      ];
    };
  };
}
