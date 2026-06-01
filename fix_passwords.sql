USE campuseats;

UPDATE users SET `password` = '$2a$10$C4uxyTywx0ukqP2Fy9IvNOQrW9KTwV0BQ9dI8jN7PJgNt.L6yYtAK'
WHERE email = 'admin@campuseats.com';

UPDATE users SET `password` = '$2a$10$w.NR/xu4EgUuCkY/0lgUDO4rf0W2tcCmN8dorbaoMVw3ECV98hfJa'
WHERE email = 'operator@campuseats.com';

UPDATE users SET `password` = '$2a$10$7x7tQSTvz/h5oABSg/AY1.2TIOI1bT.tnZFtvxYn2NXN924kuZNK6'
WHERE email = 'student@campuseats.com';

SELECT email, `role`, LEFT(`password`,10) AS prefix FROM users;
