INSERT INTO `products` (`id`, `category_id`, `name`, `description`, `old_price`, `new_price`, `is_hot`, `image_url`, `is_active`) VALUES
('p1', 'c1', 'Tra sua', 'Mo ta', 30000, 35000, 1, 'img.png', 1),
('p2', 'c1', 'Ca phe sua', 'Mo ta 2', 20000, 25000, 0, 'img2.png', 1);

INSERT INTO `addresses` (`id`, `user_phone`, `name`, `phone`, `street`, `ward`, `district`, `city`, `is_default`) VALUES
('a1', '0900000000', 'Nha', '0900000001', 'Duong 1', 'Phuong 1', 'Quan 1', 'HCM', 1);