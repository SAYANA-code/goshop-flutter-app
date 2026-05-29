const express = require('express');
const adminRouter = express.Router();
const admin = require('../middlewares/admin');
const { Product } = require('../models/product');
const Order = require('../models/order'); // default export — do NOT destructure

//ADD PRODUCT
adminRouter.post('/admin/add-product', admin, async (req, res) => {
    try {
        const { name, description, quantity, images, price, category } = req.body;
        let product = new Product({
            name,
            description,
            images,
            quantity,
            price,
            category
        });
        product = await product.save();
        res.json(product);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});
// CHANGE ORDER STATUS
adminRouter.post('/admin/change-order-status', admin, async (req, res) => {
    try {
        const { id, status } = req.body;
 
        console.log(`[POST /admin/change-order-status] id=${id}, requested status=${status}`);
 
        // ✅ FIX: Validate status range (0–3 are the only valid values matching the 4 stepper steps).
        // Previously there was no validation, so a client bug sending status=4 would be
        // saved to the DB, causing the UI to silently break on reload (step index 4 is out of range).
        if (status === undefined || status === null) {
            console.warn(`[POST /admin/change-order-status] Missing status in request body.`);
            return res.status(400).json({ error: 'status is required' });
        }
 
        const MIN_STATUS = 0;
        const MAX_STATUS = 3;
 
        if (typeof status !== 'number' || status < MIN_STATUS || status > MAX_STATUS) {
            console.warn(`[POST /admin/change-order-status] Invalid status value: ${status}. Must be ${MIN_STATUS}–${MAX_STATUS}.`);
            return res.status(400).json({ error: `status must be between ${MIN_STATUS} and ${MAX_STATUS}` });
        }
 
        let order = await Order.findById(id);
        if (!order) {
            console.warn(`[POST /admin/change-order-status] Order not found: id=${id}`);
            return res.status(404).json({ error: 'Order not found' });
        }
 
        console.log(`[POST /admin/change-order-status] Order found. Current status=${order.status} → new status=${status}`);
 
        order.status = status;
        order = await order.save();
 
        console.log(`[POST /admin/change-order-status] ✅ Status updated successfully for order id=${id}`);
        res.json(order);
    } catch (e) {
        console.error('[POST /admin/change-order-status] Error:', e.message);
        res.status(500).json({ error: e.message });
    }
});
 

//Get all our products
adminRouter.get('/admin/get-products', admin, async (req, res) => {
    try {
        const products = await Product.find({});
        res.json(products);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

//delete product
adminRouter.post('/admin/delete-product', admin, async (req, res) => {
    try {
        const { id } = req.body;
        console.log('Deleting product with ID:', id);

        if (!id) {
            return res.status(400).json({ error: 'Product ID is required' });
        }

        let product = await Product.findByIdAndDelete(id);

        if (!product) {
            return res.status(404).json({ error: 'Product not found' });
        }

        res.json({ msg: 'Product deleted successfully', product });
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

//Get all our orders
adminRouter.get('/admin/get-orders', admin, async (req, res) => {
    try {
        const orders = await Order.find({});
        console.log(`[GET /admin/get-orders] Found ${orders.length} order(s)`);
        res.json(orders);
    } catch (e) {
        console.error('[GET /admin/get-orders] Error:', e.message);
        res.status(500).json({ error: e.message });
    }
});

adminRouter.get('/admin/analytics', admin, async (req, res) => {
    try {
        const orders = await Order.find({});
        let totalEarning = 0;

        for (let i = 0; i < orders.length; i++) {
            for (let j = 0; j < orders[i].products.length; j++) {
                const qty = orders[i].products[j].quantity || 0;
                const price = orders[i].products[j].product?.price || 0; // ✅ FIX: guard against undefined price
                totalEarning += qty * price;
            }
        }

        console.log(`[GET /admin/analytics] totalEarning calculated: ${totalEarning}`);

        // CATEGORY WISE ORDER FETCHING
        let mobileEarnings = await fetchCategoryWiseProduct('Mobiles');
        let essentialsEarnings = await fetchCategoryWiseProduct('Essentials');
        let appliancesEarnings = await fetchCategoryWiseProduct('Appliances');
        let booksEarnings = await fetchCategoryWiseProduct('Books');
        let fashionEarnings = await fetchCategoryWiseProduct('Fashion');

        console.log(`[GET /admin/analytics] category breakdown — Mobiles:${mobileEarnings} Essentials:${essentialsEarnings} Appliances:${appliancesEarnings} Books:${booksEarnings} Fashion:${fashionEarnings}`);

        res.json({
            totalEarning,
            mobileEarnings,
            essentialsEarnings,
            appliancesEarnings,
            booksEarnings,
            fashionEarnings,
        });
    } catch (error) {
        console.error('[GET /admin/analytics] Error:', error.message); // ✅ FIX: was using `e` but catch variable is `error`
        res.status(500).json({ error: error.message });
    }
});

async function fetchCategoryWiseProduct(category) {
    let earnings = 0;
    // ✅ FIX: Correct MongoDB path is 'products.product.category', not 'product.products.category'
    let categoryOrders = await Order.find({
        'products.product.category': category,
    });
    console.log(`[fetchCategoryWiseProduct] category=${category} matchedOrders=${categoryOrders.length}`);
    for (let i = 0; i < categoryOrders.length; i++) {
        for (let j = 0; j < categoryOrders[i].products.length; j++) {
            const item = categoryOrders[i].products[j];
            if (item.product?.category === category) {
                const qty = item.quantity || 0;
                const price = item.product?.price || 0;
                earnings += qty * price;
            }
        }
    }
    return earnings;
}


module.exports = adminRouter;