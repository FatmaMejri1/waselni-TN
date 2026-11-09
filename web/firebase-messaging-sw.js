importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyBeN2h_j86PNlfsVUZnX3eVGszc4rw6xBY",
  appId: "1:841103408574:web:2ff9352bb315636e888def",
  messagingSenderId: "841103408574",
  projectId: "waselni-8bc57",
  authDomain: "waselni-8bc57.firebaseapp.com",
  storageBucket: "waselni-8bc57.firebasestorage.app",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log("[firebase-messaging-sw.js] Received background message ", payload);
  const notificationTitle = payload.notification?.title || "Waselni";
  const notificationOptions = {
    body: payload.notification?.body || "",
    icon: "/favicon.png",
    data: payload.data,
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});

