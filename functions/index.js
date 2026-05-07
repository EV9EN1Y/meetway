const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.sendPushOnNewMessage = functions.firestore
  .document('chats/{chatId}')
  .onUpdate(async (change, context) => {
    const newData = change.after.data();
    const previousData = change.before.data();

    if (newData.lastMessage === previousData.lastMessage) {
      return null;
    }

    const participants = newData.participants;
    const senderId = newData.lastMessageSenderId;
    const recipients = participants.filter((id) => id !== senderId);
    const tokens = [];

    for (const userId of recipients) {
      const userDoc = await admin.firestore()
        .collection('users')
        .doc(userId)
        .get();
      
      if (userDoc.exists && userDoc.data().fcmToken) {
        tokens.push(userDoc.data().fcmToken);
      }
    }

    if (tokens.length === 0) {
      return null;
    }

    const message = {
      notification: {
        title: 'Новое сообщение',
        body: newData.lastMessage,
      },
      tokens: tokens,
    };

    return admin.messaging().sendMulticast(message);
  });
