const products = [
{id:1,name:"Điện thoại Nova X",category:"Điện thoại",price:5990000,old:6990000,emoji:"📱",discount:14,rating:"4.8",reviews:120},
{id:2,name:"Laptop AirBook 14",category:"Laptop",price:13490000,old:15990000,emoji:"💻",discount:16,rating:"4.7",reviews:98},
{id:3,name:"Áo khoác basic unisex",category:"Thời trang",price:329000,old:459000,emoji:"🧥",discount:28,rating:"4.8",reviews:76},
{id:4,name:"Giày thể thao năng động",category:"Giày dép",price:799000,old:999000,emoji:"👟",discount:20,rating:"4.9",reviews:145},
{id:5,name:"Nồi chiên không dầu",category:"Gia dụng",price:1199000,old:1599000,emoji:"🍟",discount:25,rating:"4.6",reviews:64},
{id:6,name:"Bộ dưỡng da dịu nhẹ",category:"Mỹ phẩm",price:499000,old:650000,emoji:"🧴",discount:23,rating:"4.8",reviews:52},
{id:7,name:"Gấu bông dễ thương",category:"Đồ chơi",price:199000,old:259000,emoji:"🧸",discount:23,rating:"4.9",reviews:88},
{id:8,name:"Sổ tay sáng tạo",category:"Sách",price:79000,old:99000,emoji:"📚",discount:20,rating:"4.7",reviews:41},
{id:9,name:"Tai nghe không dây",category:"Điện thoại",price:690000,old:890000,emoji:"🎧",discount:22,rating:"4.6",reviews:102},
{id:10,name:"Balo đi học đa năng",category:"Thời trang",price:299000,old:399000,emoji:"🎒",discount:25,rating:"4.8",reviews:64},
{id:11,name:"Đèn bàn học LED",category:"Gia dụng",price:189000,old:249000,emoji:"💡",discount:24,rating:"4.5",reviews:39},
{id:12,name:"Chuột máy tính không dây",category:"Laptop",price:159000,old:219000,emoji:"🖱️",discount:27,rating:"4.7",reviews:73}
];
const money = n => n.toLocaleString("vi-VN")+"đ";
let cart = JSON.parse(localStorage.getItem("shopnhanh_cart") || "{}");
let activeCategory = "Tất cả", query = "";
const grid = document.getElementById("productGrid");
function renderProducts(){
 const list = products.filter(p => (activeCategory==="Tất cả" || p.category===activeCategory) && p.name.toLowerCase().includes(query.toLowerCase()));
 document.getElementById("heading").textContent = activeCategory==="Tất cả" ? (query ? "Kết quả tìm kiếm" : "Sản phẩm nổi bật") : activeCategory;
 document.getElementById("resultCount").textContent = list.length+" sản phẩm";
 document.getElementById("emptyState").classList.toggle("hidden",list.length!==0);
 grid.innerHTML = list.map(p=>`<article class="product"><span class="discount">-${p.discount}%</span><div class="product-image">${p.emoji}</div><h3>${p.name}</h3><div class="stars">★★★★★ <span style="color:#8793a3">(${p.reviews})</span></div><div class="price">${money(p.price)}</div><div class="old-price">${money(p.old)}</div><button class="add-btn" data-add="${p.id}">+ Thêm vào giỏ</button></article>`).join("");
}
function saveCart(){localStorage.setItem("shopnhanh_cart",JSON.stringify(cart));renderCart();}
function renderCart(){
 const count=Object.values(cart).reduce((a,b)=>a+b,0);
 document.getElementById("cartCount").textContent=count;
 const items=products.filter(p=>cart[p.id]);
 document.getElementById("cartItems").innerHTML=items.length?items.map(p=>`<div class="cart-item"><div class="cart-emoji">${p.emoji}</div><div><h4>${p.name}</h4><p>${money(p.price)}</p><div class="qty"><button data-change="${p.id}" data-step="-1">−</button><span>${cart[p.id]}</span><button data-change="${p.id}" data-step="1">+</button></div></div><button class="remove" data-remove="${p.id}">Xóa</button></div>`).join(""):'<p>Giỏ hàng đang trống. Hãy thêm sản phẩm bạn yêu thích nhé!</p>';
 document.getElementById("cartTotal").textContent=money(items.reduce((sum,p)=>sum+p.price*cart[p.id],0));
}
document.addEventListener("click",e=>{
 const add=e.target.closest("[data-add]"); if(add){const id=add.dataset.add;cart[id]=(cart[id]||0)+1;saveCart();add.textContent="✓ Đã thêm";setTimeout(()=>{if(add.isConnected)add.textContent="+ Thêm vào giỏ"},900);}
 const cat=e.target.closest("[data-category]");if(cat){activeCategory=cat.dataset.category;document.querySelectorAll(".category").forEach(b=>b.classList.toggle("active",b.dataset.category===activeCategory));query="";document.getElementById("searchInput").value="";renderProducts();document.getElementById("products").scrollIntoView({behavior:"smooth"});}
 const change=e.target.closest("[data-change]");if(change){const id=change.dataset.change;cart[id]=(cart[id]||0)+Number(change.dataset.step);if(cart[id]<=0)delete cart[id];saveCart();}
 const remove=e.target.closest("[data-remove]");if(remove){delete cart[remove.dataset.remove];saveCart();}
});
document.getElementById("searchForm").addEventListener("submit",e=>{e.preventDefault();query=document.getElementById("searchInput").value.trim();activeCategory="Tất cả";document.querySelectorAll(".category").forEach(b=>b.classList.toggle("active",b.dataset.category==="Tất cả"));renderProducts();document.getElementById("products").scrollIntoView({behavior:"smooth"});});
document.getElementById("searchInput").addEventListener("input",e=>{if(!e.target.value){query="";renderProducts();}});
const overlay=document.getElementById("overlay");
document.getElementById("openCart").onclick=()=>{renderCart();overlay.classList.remove("hidden")};
document.getElementById("closeCart").onclick=()=>overlay.classList.add("hidden");
overlay.addEventListener("click",e=>{if(e.target===overlay)overlay.classList.add("hidden")});
document.getElementById("checkout").onclick=()=>{const count=Object.values(cart).reduce((a,b)=>a+b,0);if(!count){alert("Giỏ hàng của bạn đang trống!");return;}alert("Đây là website demo. Chức năng đặt hàng thật cần kết nối máy chủ và cơ sở dữ liệu.");};
document.getElementById("accountBtn").onclick=()=>alert("Đây là bản demo giao diện. Chức năng đăng nhập cần được phát triển thêm.");
document.getElementById("toggleCategories").onclick=()=>document.getElementById("sidebar").classList.toggle("show");
document.getElementById("newsletterForm").addEventListener("submit",e=>{e.preventDefault();alert("Cảm ơn bạn đã đăng ký nhận tin!");e.target.reset();});
renderProducts();renderCart();
